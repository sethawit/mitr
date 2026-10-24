import 'dart:convert';
import 'dart:math';

import '../../l10n/l10n.dart';
import '../models/care.dart';

typedef Reply = (int, Object?);
typedef Json = Map<String, dynamic>;

/// The recorded demo data (`backend/app/demo_snapshot.py`) answering API
/// paths the way the backend does, so every feature can be shown before a
/// production API exists. Used through `MockDataSource`.
///
/// Reads come from the recording: each demo person's own records and, in
/// the Family view, those of the people who share with them, in Thai and
/// English. Changes are kept in memory until the app restarts. A new item
/// borrows the shape of a recorded one of its kind and is added wherever
/// its owner's records show (their own view and every Family view of
/// them); an edit or deletion reaches every copy, in both languages.
class MockStore {
  MockStore(this.data);

  final Json data;
  int _next = 0;
  final _random = Random();

  static const prefix = '/api/v1';
  static const tokenPrefix = 'demo:';
  static const _langs = ['th', 'en'];

  Json get _responses => data['responses'] as Json;

  /// The people a tester can be, keyed by email.
  Json get people => data['people'] as Json;

  /// The status and JSON body the backend would give for this call. [who]
  /// is the demo person's email; [subject] the person looked at, if not
  /// themselves.
  Reply handle(
    String method,
    String path, {
    Map<String, String> query = const {},
    String? who,
    String lang = 'th',
    String? subject,
    bool stepUp = false,
    dynamic body,
  }) {
    // As on the backend, a person's inbox is theirs whichever circle is open.
    if (path.startsWith('$prefix/me/notifications')) subject = null;
    final subjectKey = subject ?? '-';
    if (method == 'GET') {
      if (path.startsWith('$prefix/assistant/articles/')) {
        return _article(path.split('/').last, lang);
      }
      if (path.startsWith('$prefix/invites/')) {
        return _invite(path.split('/').last);
      }
      return _get(path, {...query, 'for': ?subject}, who, lang, subjectKey) ??
          (404, {'detail': l10nFor(lang).demoNoData});
    }
    final b = body is Map ? body.cast<String, dynamic>() : <String, dynamic>{};
    final route = path.replaceFirst(prefix, '');
    final parts = route.split('/');
    final id = parts.length > 3 ? parts[3] : '';
    final w = _Write(this, who, subjectKey, lang);
    if (!stepUp && _widensAccess(method, route, id, b, lang)) {
      return (403, {'detail': 'reauth_required'});
    }
    return switch ((method, route)) {
      // Any password, as at sign-in: there are no real accounts here.
      ('POST', '/me/reauth') => (
        200,
        {'reauthToken': 'demo-reauth', 'expiresIn': 600},
      ),
      ('POST', '/auth/signin') => _signIn(b, lang),
      ('POST', '/auth/signup') => _signUp(b, lang),
      ('POST', '/auth/forgot/code') ||
      ('POST', '/auth/forgot/reset') => (204, null),
      ('POST', '/me/verify-email') ||
      ('POST', '/me/verify-email/resend') => w.verifyEmail(),
      ('POST', '/me/sign-out-everywhere') || ('DELETE', '/me') => (204, null),
      ('POST', '/me/join') => _readOnly(lang),
      ('POST', '/me/consents') => w.consent(b),
      ('POST', '/me/living-will/opened') => w.openedLivingWill(),
      ('POST', '/me/passing-report/withdraw') => w.withdrawPassingReport(),
      ('POST', '/me/passing-report/dispute') => w.disputePassing(),
      ('POST', '/me/notifications/read') => w.readNotifications(b),
      ('POST', '/chat/next') => (200, _chat(b, lang)),
      ('POST', '/assistant/ask') => (200, _ask(b['question'] as String, lang)),
      ('POST', '/assistant/escalate') ||
      ('POST', '/me/analysis/referral') => (201, {'id': w.newId('req')}),
      ('PUT', '/me/analysis/goals') => w.goals(b),
      ('PUT', '/me/plan') => w.savePlan(),
      ('PUT', '/me/funeral-order') => w.saveOrder(b),
      ('POST', '/funeral/package') => _package(b, lang),
      ('POST', '/me/funeral-order/confirm') => w.confirmOrder(),
      ('POST', '/me/therapy-plans') => w.bookTherapy(b),
      ('POST', '/me/files') => w.add(
        '/me/files',
        (_) => {
          ...b,
          'id': w.newId('file'),
          'audience': w.subject == '-' ? 'private' : null,
          'sharedWith': <String>[],
          'note': null,
          'uploadedAt': _now(),
        },
      ),
      ('POST', '/me/vault') => w.add(
        '/me/vault',
        (_) => {...b, 'id': w.newId('vi'), 'updatedAt': _now()},
      ),
      ('POST', '/me/messages') => w.add(
        '/me/messages',
        (_) => {
          'deliver': 'after_passing',
          'deliverOn': null,
          'recipientMemberIds': [],
          ...b,
          'id': w.newId('msg'),
          'releasedAt': null,
          'updatedAt': _now(),
        },
      ),
      ('POST', '/me/family') => w.invite(b),
      ('POST', '/me/tasks') => w.addTask(b),
      ('POST', '/me/tasks/after-loss') => w.afterLoss(),
      ('POST', '/me/wishes/draft') => w.draftWishes(),
      ('PUT', '/me/wishes') => w.approveWishes(b),
      ('PUT', '/me/memorial') => w.memorial(b),
      ('POST', '/me/memories') => w.addMemory(b),
      ('POST', '/me/service-requests') => w.request(b),
      ('POST', '/me/claims') => w.startClaim(b),
      ('POST', '/me/inquiries') => w.ask(b),
      ('POST', '/me/policies') => w.add(
        '/me/policies',
        (_) => _policy(b, w.newId('pol')),
      ),
      _ => _byId(w, method, route, id, b, lang),
    };
  }

  /// Changes to one item, addressed by its id.
  Reply _byId(
    _Write w,
    String method,
    String route,
    String id,
    Json b,
    String lang,
  ) {
    final collection = route.split('/').take(3).join('/');
    if (method == 'DELETE') {
      if (collection == '/me/memories') return w.removeMemory(id);
      if (collection == '/me/family' &&
          _find(collection, id, lang)?['joined'] == true) {
        return (409, {'detail': 'already_joined'});
      }
      _removeEverywhere(collection, id);
      return (204, null);
    }
    if (route.endsWith('/confirm') && collection == '/me/therapy-plans') {
      final mode = _find('/me/therapy-plans', id, lang)?['mode'];
      return _patch('/me/therapy-plans', id, {
        'status': mode == 'now' ? 'scheduled' : 'waiting_activation',
      }, lang);
    }
    if (route.endsWith('/help')) {
      return _patch('/me/claims', id, {'helpRequested': true}, lang);
    }
    if (route.endsWith('/consent')) {
      final agree = b['agree'] == true;
      return _patch('/me/inquiries', id, {
        'status': agree ? 'sent' : 'withdrawn',
        'awaitingMyConsent': false,
      }, lang);
    }
    if (route.endsWith('/withdraw')) {
      return _patch('/me/inquiries', id, {'status': 'withdrawn'}, lang);
    }
    if (collection == '/me/plan') {
      return w.tickPlanItem(route.split('/').last, b['done'] == true);
    }
    if (collection == '/me/policies') {
      return _patch('/me/policies', id, _policy(b, id), lang);
    }
    if (collection == '/me/family' && route.endsWith('/code')) {
      return _patch(collection, id, {
        'code': _code(),
        'codeExpiresAt': DateTime.now()
            .toUtc()
            .add(const Duration(days: 14))
            .toIso8601String(),
      }, lang);
    }
    if (collection == '/me/tasks' && route.endsWith('/claim')) {
      final me = w.subject == '-'
          ? 'patient'
          : (w._body('/me/family-view') as Map?)?['memberId'];
      final task = _find(collection, id, lang);
      if (task == null) return (404, {'detail': 'unknown_task'});
      if (task['status'] != 'todo') return (409, {'detail': 'task_closed'});
      final needed = task['helpersNeeded'] as int? ?? 1;
      if (needed > 1) {
        final helpers = [...?(task['helpers'] as List?)];
        if (helpers.contains(me)) return (200, task);
        if (helpers.length >= needed) {
          return (409, {'detail': 'already_taken'});
        }
        return _patch(collection, id, {
          'helpers': [...helpers, me],
        }, lang);
      }
      if (task['assignee'] != null && task['assignee'] != me) {
        return (409, {'detail': 'already_taken'});
      }
      return _patch(collection, id, {'assignee': me}, lang);
    }
    if (collection == '/me/tasks' && route.endsWith('/release')) {
      final me = w.subject == '-'
          ? 'patient'
          : (w._body('/me/family-view') as Map?)?['memberId'];
      final task = _find(collection, id, lang);
      if (task == null) return (404, {'detail': 'unknown_task'});
      if ((task['helpersNeeded'] as int? ?? 1) > 1) {
        final helpers = [...?(task['helpers'] as List?)];
        if (task['status'] != 'todo' || !helpers.contains(me)) {
          return (409, {'detail': 'not_yours'});
        }
        return _patch(collection, id, {
          'helpers': [...helpers]..remove(me),
        }, lang);
      }
      if (task['status'] != 'todo' || task['assignee'] != me) {
        return (409, {'detail': 'not_yours'});
      }
      return _patch(collection, id, {'assignee': null}, lang);
    }
    if (collection == '/me/tasks' && b['status'] == 'done') {
      b = {...b, 'doneBy': w.name, 'doneAt': _now()};
    }
    if (collection == '/me/tasks' && b['helpersNeeded'] is int) {
      final task = _find(collection, id, lang);
      if (task == null) return (404, {'detail': 'unknown_task'});
      final was = task['helpersNeeded'] as int? ?? 1;
      final needed = b['helpersNeeded'] as int;
      final holders = was > 1
          ? [...?(task['helpers'] as List?)]
          : [?task['assignee']];
      if (holders.length > needed) {
        return (409, {'detail': 'more_helpers_than_that'});
      }
      if (needed > 1 && (b['assignee'] != null || b['clearAssignee'] == true)) {
        return (422, {'detail': 'helpers_sign_up_themselves'});
      }
      b = {
        ...b,
        if (needed > 1) ...{'assignee': null, 'helpers': holders},
        if (needed == 1 && was > 1) ...{
          'assignee': holders.firstOrNull,
          'helpers': <Object?>[],
        },
      };
    }
    if (collection == '/me/tasks' && b['clearAssignee'] == true) {
      b = {...b, 'assignee': null};
    }
    final found = _find(collection, id, lang);
    if (found == null) return _readOnly(lang);
    return _patch(collection, id, {...b, 'updatedAt': _now()}, lang);
  }

  // ------------------------------------------------------------- accounts

  Reply _session(String email) => (
    200,
    {
      'token': '$tokenPrefix$email',
      'account': (people[email] as Map)['account'],
    },
  );

  Reply _signIn(Json b, String lang) {
    final email = (b['email'] as String? ?? '').trim().toLowerCase();
    // Any password opens a demo person: there are no real accounts here.
    return people.containsKey(email)
        ? _session(email)
        : (401, {'detail': 'wrong_credentials'});
  }

  /// A new demo person, starting from the recorded blank account.
  Reply _signUp(Json b, String lang) {
    if ((b['inviteCode'] as String? ?? '').isNotEmpty) return _readOnly(lang);
    final email = (b['email'] as String? ?? '').trim().toLowerCase();
    if (people.containsKey(email)) return (409, {'detail': 'email_taken'});
    final blank = data['blank'] as Json;
    final name = (b['name'] as String? ?? '').trim();
    final account = {
      ..._copy(blank['account']) as Json,
      'email': email,
      'name': name,
      'emailVerified': false,
    };
    people[email] = {'name': name, 'account': account};
    _responses[email] = {
      for (final lang in _langs)
        lang: {'-': _copy((blank['responses'] as Json)[lang])},
    };
    for (final lang in _langs) {
      final me = _rows(email, lang, '-')?['GET $prefix/me'];
      if (me is Map) me['body'] = account;
    }
    return _session(email);
  }

  Reply _invite(String code) {
    for (final list in _allLists('/me/family')) {
      for (final m in list) {
        if (m is Map && m['code'] == code && m['joined'] != true) {
          return (
            200,
            {
              'code': code,
              'patientName': _nameOf(m['patientId'] as String?) ?? '',
              'relation': m['relation'],
              'expiresAt': m['codeExpiresAt'],
            },
          );
        }
      }
    }
    return (404, {'detail': 'invalid_invite'});
  }

  String? emailOf(String personId) {
    for (final e in people.entries) {
      if (((e.value as Map)['account'] as Map)['personId'] == personId) {
        return e.key;
      }
    }
    return null;
  }

  String? _nameOf(String? personId) => personId == null
      ? null
      : (people[emailOf(personId)] as Map?)?['name'] as String?;

  // ---------------------------------------------------------------- reads

  Json _shared(String lang) => (_responses['_'] as Json)[lang] as Json;

  Json? _rows(String? who, String lang, String subject) {
    final person = _responses[who] as Json?;
    final byLang = person?[lang] as Json?;
    return byLang?[subject] as Json?;
  }

  static String key(String path, Map<String, String> query) {
    final q = {...query}..remove('for');
    if (q.isEmpty) return 'GET $path';
    final keys = q.keys.toList()..sort();
    final pairs = keys.map(
      (k) =>
          '${Uri.encodeQueryComponent(k)}=${Uri.encodeQueryComponent(q[k]!)}',
    );
    return 'GET $path?${pairs.join('&')}';
  }

  Reply? _get(
    String path,
    Map<String, String> query,
    String? who,
    String lang,
    String subject,
  ) {
    final k = key(path, query);
    final hit = _rows(who, lang, subject)?[k] ?? _shared(lang)[k];
    if (hit != null) return ((hit as Map)['status'] as int, hit['body']);
    if (path == '$prefix/funeral/vendors') {
      final area = _shared(lang)[key(path, {'area': query['area'] ?? ''})];
      if (area != null) {
        final prefs = {...query}..remove('area');
        final vendors = ((area as Map)['body'] as List).cast<Map>();
        return (200, prefs.isEmpty ? vendors : _rank(vendors, prefs));
      }
    }
    if (path == '$prefix/therapists') return _therapists(query, lang);
    return null;
  }

  /// Recorded at 20 km for one age per group; narrowed to the asked distance.
  Reply? _therapists(Map<String, String> q, String lang) {
    final age = int.tryParse(q['age'] ?? '') ?? 40;
    final group = age <= 12
        ? 9
        : age <= 19
        ? 16
        : age < 60
        ? 40
        : 70;
    final hit =
        _shared(lang)[key('$prefix/therapists', {
          'age': '$group',
          'grief': q['grief'] ?? 'true',
          'hospital': q['hospital'] ?? '',
          'language': q['language'] == 'en' ? 'en' : 'th',
          'maxKm': '20',
        })];
    if (hit == null) return null;
    final km = double.tryParse(q['maxKm'] ?? '') ?? 20;
    return (
      200,
      [
        for (final t in (hit as Map)['body'] as List)
          if (((t as Map)['distanceKm'] as num? ?? 0) <= km) t,
      ],
    );
  }

  /// Every recorded list at [path], every person, view and language.
  Iterable<List<dynamic>> _allLists(String path) sync* {
    for (final byLang in _responses.values) {
      for (final bySubject in (byLang as Map).values) {
        for (final rows in (bySubject as Map).values) {
          final hit = (rows as Map)['GET $prefix$path'];
          if (hit is Map && hit['body'] is List) yield hit['body'] as List;
        }
      }
    }
  }

  /// As on the server: giving a family member more than the default, or
  /// letting more people open a file, asks for the password again; taking
  /// away never does.
  bool _widensAccess(
    String method,
    String route,
    String id,
    Json b,
    String lang,
  ) {
    const basic = {'funeral', 'tasks'};
    Set<String> access(Object? role, Object? permissions) =>
        role == 'coordinator'
        ? shareCategories.toSet()
        : {...?(permissions as List?)?.cast<String>()};
    if (method == 'POST' && route == '/me/family') {
      final given = access(b['role'], b['permissions'] ?? basic.toList());
      return given.difference(basic).isNotEmpty;
    }
    if (method == 'PATCH' && route == '/me/family/$id') {
      final m = _find('/me/family', id, lang);
      if (m == null) return false;
      final before = access(m['role'], m['permissions']);
      final after = access(
        b['role'] ?? m['role'],
        b['permissions'] ?? m['permissions'],
      );
      return after.difference(before).isNotEmpty;
    }
    if (method == 'PATCH' && route == '/me/files/$id') {
      final f = _find('/me/files', id, lang);
      if (f == null) return false;
      // The circle is everyone given documents access, as on the server.
      final circle = {
        for (final m in _beside('/me/files', id, '/me/family', lang))
          if (m['role'] == 'coordinator' ||
              ((m['permissions'] as List?) ?? []).contains('documents'))
            m['id'] as String,
      };
      Set<String> reach(Json f) => f['release'] != 'now'
          ? {}
          : switch (f['audience']) {
              'selected' => {...?(f['sharedWith'] as List?)?.cast<String>()},
              'circle' => circle,
              _ => {},
            };
      return reach({...f, ...b}).difference(reach(f)).isNotEmpty;
    }
    return false;
  }

  /// The [other] list of whoever's [path] list holds [id].
  List<Json> _beside(String path, String id, String other, String lang) {
    for (final e in _responses.values) {
      final bySubject = (e as Map)[lang];
      if (bySubject is! Map) continue;
      for (final rows in bySubject.values) {
        final hit = (rows as Map)['GET $prefix$path'];
        if (hit is Map &&
            hit['body'] is List &&
            (hit['body'] as List).any((x) => x is Map && x['id'] == id)) {
          final list = rows['GET $prefix$other'];
          return [
            if (list is Map && list['body'] is List)
              for (final x in list['body'] as List)
                if (x is Map) x.cast<String, dynamic>(),
          ];
        }
      }
    }
    return const [];
  }

  Json? _find(String path, String id, String lang) {
    for (final e in _responses.values) {
      final bySubject = (e as Map)[lang];
      if (bySubject is! Map) continue;
      for (final rows in bySubject.values) {
        final hit = (rows as Map)['GET $prefix$path'];
        if (hit is Map && hit['body'] is List) {
          for (final item in hit['body'] as List) {
            if (item is Map && item['id'] == id) return item.cast();
          }
        }
      }
    }
    return null;
  }

  /// Applies [changes] to item [id] wherever it is listed; claims' tasks too.
  Reply _patch(String path, String id, Json changes, String lang) {
    Object? found;
    void visit(List list, String inLang) {
      for (final item in list) {
        if (item is Map && item['id'] == id) {
          item.addAll(_copy(changes) as Json);
          if (inLang == lang) found = item;
        }
      }
    }

    _responses.forEach((_, byLang) {
      (byLang as Map).forEach((inLang, bySubject) {
        for (final rows in (bySubject as Map).values) {
          final hit = (rows as Map)['GET $prefix$path'];
          if (hit is Map && hit['body'] is List) {
            visit(hit['body'] as List, inLang as String);
          }
          final claims = rows['GET $prefix/me/claims'];
          if (path == '/me/tasks' && claims is Map && claims['body'] is List) {
            for (final c in claims['body'] as List) {
              visit((c as Map)['tasks'] as List? ?? const [], inLang as String);
            }
          }
        }
      });
    });
    return found == null ? (404, {'detail': 'not_found'}) : (200, found);
  }

  void _removeEverywhere(String path, String id) {
    for (final list in _allLists(path)) {
      list.removeWhere((x) => x is Map && x['id'] == id);
    }
  }

  // ---------------------------------------------------------- recordings

  /// The planning conversation: Mitr's side follows the recorded script,
  /// one recorded turn per answer; what the person said is their own.
  Json _chat(Json b, String lang) {
    final turns = ((data['chat'] as Json)[lang] as Json)['turns'] as List;
    final state = b['state'] as Json;
    final input = b['input'] as Json? ?? const {};
    final messages = [...(state['messages'] as List? ?? const [])];
    if (input['event'] == 'start' || messages.isEmpty) {
      return _copy(turns.first) as Json;
    }
    final said = messages.where((m) => (m as Map)['from'] == 'patient').length;
    final from = turns[min(said, turns.length - 1)] as Json;
    final to = turns[min(said + 1, turns.length - 1)] as Json;
    // Mitr's lines in the next turn, after the recorded person's answer.
    final recorded = (to['messages'] as List).skip(
      (from['messages'] as List).length + 1,
    );
    final open = messages.lastWhere(
      (m) => (m as Map)['question'] != null,
      orElse: () => null,
    );
    return {
      ...to,
      'messages': [
        ...messages,
        {
          'from': 'patient',
          'text': _saidText(input, open == null ? null : open['question']),
          'at': _now(),
          'question': null,
          'cards': [],
          'quietQuestion': false,
        },
        ..._copy(recorded.toList()) as List,
      ],
    };
  }

  String _saidText(Json input, dynamic question) {
    final text = (input['text'] as String? ?? '').trim();
    if (text.isNotEmpty) return text;
    final ids = ((input['answer'] as Map?)?['optionIds'] as List? ?? const [])
        .cast<String>();
    final options = (question as Map?)?['options'] as List? ?? const [];
    return [
      for (final o in options)
        if (ids.contains((o as Map)['id'])) o['label'],
    ].join(', ');
  }

  Reply _package(Json b, String lang) {
    final vendors =
        (_shared(lang)[key('$prefix/funeral/vendors', {
                  'area': '${b['areaId']}',
                })]
                as Map?)?['body']
            as List? ??
        const [];
    final p = (b['preferences'] as Map? ?? const {}).cast<String, dynamic>();
    final ranked = _rank(vendors.cast<Map>(), p);
    final picks = <String, String>{};
    for (final kind in const ['temple', 'coffin', 'flower', 'food']) {
      final ofKind = ranked.where((v) => v['kind'] == kind).toList();
      if (ofKind.isEmpty) continue;
      final best = ofKind.map((v) => _score(v, p)).reduce(max);
      final fitting = ofKind.where((v) => _score(v, p) == best).toList()
        ..sort((a, c) {
          final far = _far(a).compareTo(_far(c));
          return far != 0 ? far : (a['price'] as num).compareTo(c['price']);
        });
      picks[kind] = fitting.first['id'] as String;
    }
    return (200, picks);
  }

  // As backend/app/engine/funeral.py: places of another faith are left out,
  // best fit first, then the cheapest on a low budget, else the nearest.
  static const _faiths = {'buddhist', 'christian', 'muslim'};

  static int _far(Map v) => ((v['distanceKm'] as num?) ?? 0) > 15 ? 1 : 0;

  static bool _fits(Map v, Map<String, dynamic> p) {
    final religion = p['religion'] ?? 'buddhist';
    return v['kind'] != 'temple' ||
        !_faiths.contains(religion) ||
        (v['tags'] as List).contains(religion);
  }

  static int _score(Map v, Map<String, dynamic> p) {
    final wanted = switch (v['kind']) {
      'coffin' => p['coffin'] ?? 'simple',
      'flower' => p['flowers'] ?? 'white',
      'food' => p['food'] ?? 'thai',
      _ => null,
    };
    final tags = (v['tags'] as List).cast<String>();
    var s = wanted != null && tags.contains(wanted) ? 2 : 0;
    final budget = p['budget'] ?? 'standard';
    if (budget == 'low' && tags.contains('budget')) s += 1;
    if (budget == 'premium' && tags.contains('premium')) s += 1;
    if (p['religion'] == 'muslim' && v['kind'] == 'food') {
      s += tags.contains('halal') ? 3 : -3;
    }
    return s;
  }

  static List<Map> _rank(List<Map> vendors, Map<String, dynamic> p) {
    final low = p['budget'] == 'low';
    num dist(Map v) => (v['distanceKm'] as num?) ?? 0;
    return vendors.where((v) => _fits(v, p)).toList()..sort((a, c) {
      final s = _score(c, p).compareTo(_score(a, p));
      if (s != 0) return s;
      if (low) {
        final price = (a['price'] as num).compareTo(c['price'] as num);
        if (price != 0) return price;
      }
      return dist(a).compareTo(dist(c));
    });
  }

  // -------------------------------------------------------------- assistant

  List<Json> get _library => (data['library'] as List).cast<Json>();

  String _say(String kind, String lang) =>
      ((data['say'] as Map)[kind] as Map)[lang] as String;

  static String t(Map field, String lang) =>
      (field[lang] ?? field['th']) as String;

  /// The backend's keyword retrieval and extractive answer, offline.
  Json _ask(String question, String lang) {
    final q = question.toLowerCase();
    if (RegExp(data['advice'] as String, caseSensitive: false).hasMatch(q)) {
      return {'answer': _say('advice', lang), 'sources': [], 'refused': true};
    }
    final words = RegExp(r'[\p{L}\p{M}\p{N}_]{4,}', unicode: true);
    final scored = <(int, int, Json)>[];
    for (final a in _library) {
      final hits = [
        for (final tag in (a['tags'] as List).cast<String>())
          if (q.contains(tag.toLowerCase())) tag.length,
      ];
      var score = 2 * hits.length;
      final title = a['title'] as Map;
      score += words
          .allMatches('${title['en']} ${title['th']}'.toLowerCase())
          .where((m) => q.contains(m.group(0)!))
          .length;
      if (score > 0) {
        scored.add((score, hits.fold(0, (m, l) => l > m ? l : m), a));
      }
    }
    if (scored.isEmpty) {
      return {'answer': _say('unknown', lang), 'sources': [], 'refused': false};
    }
    // As the backend: on a tie the longer tag wins.
    scored.sort(
      (a, b) => a.$1 != b.$1 ? b.$1.compareTo(a.$1) : b.$2.compareTo(a.$2),
    );
    final best = scored.first.$3;
    final text = t(best['body'] as Map, lang);
    final head = lang == 'en'
        ? text.split(RegExp(r'(?<=[.!?])\s+')).take(2).join(' ')
        : text.split(' ').take(3).join(' ');
    return {
      'answer': '$head [${best['id']}]',
      'sources': [
        {'id': best['id'], 'title': t(best['title'] as Map, lang)},
      ],
      'refused': false,
    };
  }

  Reply _article(String id, String lang) {
    for (final a in _library) {
      if (a['id'] != id) continue;
      return (
        200,
        {
          'id': id,
          'title': t(a['title'] as Map, lang),
          'body': t(a['body'] as Map, lang),
          'source': t(a['source'] as Map, lang),
          'reviewed': '2026-10',
        },
      );
    }
    return (404, {'detail': 'unknown_article'});
  }

  // ---------------------------------------------------------------- helpers

  Json _policy(Json body, String id) => {
    ...body,
    'id': id,
    'claimContact': null,
    'needsReview': false,
    'beneficiaries': body['beneficiaries'] ?? const [],
  };

  static Object? _copy(Object? v) => jsonDecode(jsonEncode(v));

  static String _now() => DateTime.now().toUtc().toIso8601String();

  String _code() {
    const letters = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
    return 'MITR-${List.generate(6, (_) => letters[_random.nextInt(letters.length)]).join()}';
  }

  Reply _readOnly(String lang) => (423, {'detail': l10nFor(lang).demoReadOnly});
}

/// One change made by [who], acting on [subject]'s records ('-' = own).
class _Write {
  _Write(this.store, this.who, this.subject, this.lang);

  final MockStore store;
  final String? who;
  final String subject;
  final String lang;

  static const _langs = MockStore._langs;
  String get _p => MockStore.prefix;

  Json? get _account => (store.people[who] as Map?)?['account'] as Json?;
  String get name => (_account?['name'] as String?) ?? '';
  String? get personId => _account?['personId'] as String?;

  /// Whose records this change is about.
  String? get _owner => subject == '-' ? personId : subject;

  String newId(String kind) => '${kind}_demo_${store._next++}';

  /// Every recorded view of the owner's records: their own, and each
  /// Family view of them, as (rows) per language.
  Iterable<(String, Json)> _views() sync* {
    final owner = _owner;
    if (owner == null) return;
    final ownerEmail = store.emailOf(owner);
    for (final e in store._responses.entries) {
      for (final lang in _langs) {
        final bySubject = (e.value as Map)[lang] as Map?;
        if (bySubject == null) continue;
        final view = e.key == ownerEmail ? '-' : owner;
        final rows = bySubject[view];
        if (rows is Json) yield (lang, rows);
      }
    }
  }

  Object? _field(String path, String key) => (_body(path) as Map?)?[key];

  Object? _body(String path, {String? inLang}) =>
      (store._rows(who, inLang ?? lang, subject)?['GET $_p$path']
          as Map?)?['body'];

  void _setBody(String path, Object? Function(String lang, Object? old) f) {
    for (final (l, rows) in _views()) {
      final hit = rows['GET $_p$path'];
      if (hit is Map) {
        hit['body'] = f(l, hit['body']);
        hit['status'] = 200;
      } else {
        rows['GET $_p$path'] = {'status': 200, 'body': f(l, null)};
      }
    }
  }

  /// Adds the item built per language to every view of the owner's list.
  Reply add(String path, Json Function(String lang) build) {
    final built = {for (final l in _langs) l: build(l)};
    _setBody(path, (l, old) {
      final list = old is List ? old : [];
      return [...list, MockStore._copy(built[l])];
    });
    return (201, built[lang]);
  }

  /// A recorded item of this kind, to borrow its shape.
  Json _template(String path) {
    for (final list in store._allLists(path)) {
      if (list.isNotEmpty) return MockStore._copy(list.first) as Json;
    }
    return {};
  }

  Reply verifyEmail() {
    _account?['emailVerified'] = true;
    for (final l in _langs) {
      final me = store._rows(who, l, '-')?['GET $_p/me'];
      if (me is Map && me['body'] is Map) me['body']['emailVerified'] = true;
    }
    return (204, null);
  }

  Reply consent(Json b) {
    for (final l in _langs) {
      final list = _body('/me/consents', inLang: l);
      for (final c in list as List? ?? const []) {
        if ((c as Map)['kind'] != b['kind']) continue;
        if (c['required'] == true && b['granted'] != true) {
          return (409, {'detail': 'required_consent'});
        }
        c['granted'] = b['granted'];
        c['grantedAt'] = b['granted'] == true ? MockStore._now() : null;
      }
    }
    return (200, _body('/me/consents'));
  }

  Reply readNotifications(Json b) {
    final ids = ((b['ids'] as List?) ?? const []).cast<String>();
    for (final l in _langs) {
      final n = _body('/me/notifications', inLang: l);
      if (n is! Map) continue;
      for (final item in n['items'] as List) {
        if (b['all'] == true || ids.contains((item as Map)['id'])) {
          item['read'] = true;
        }
      }
      n['unread'] = (n['items'] as List)
          .where((i) => (i as Map)['read'] != true)
          .length;
    }
    return (204, null);
  }

  Reply goals(Json b) {
    _setBody(
      '/me/analysis',
      (_, old) => {...?old as Map?, 'goals': b['goals']},
    );
    return (200, _body('/me/analysis'));
  }

  Reply savePlan() {
    final chat = store.data['chat'] as Json;
    _setBody(
      '/me/plan',
      (l, _) => MockStore._copy(((chat[l] as Json)['plan'])),
    );
    return (200, _body('/me/plan'));
  }

  Reply tickPlanItem(String item, bool done) {
    _setBody('/me/plan', (_, old) {
      final plan = old as Map;
      final list = (plan['done'] as List).cast<String>().toList()..remove(item);
      if (done) list.add(item);
      return {...plan, 'done': list};
    });
    if (item == 'living_will') _setLivingWill(reported: done);
    return (200, _body('/me/plan'));
  }

  Reply openedLivingWill() {
    _setLivingWill(openedAt: MockStore._now());
    return (
      200,
      store._rows(who, lang, '-')?['GET $_p/me/living-will']['body'],
    );
  }

  Reply withdrawPassingReport() {
    final now = store._rows(who, lang, '-')?['GET $_p/me/passing-report'];
    final status = (now?['body'] as Map?)?['status'];
    if (status != 'reported' && status != 'under_review') {
      return (
        409,
        {'detail': status == 'none' ? 'nothing_reported' : 'already_verified'},
      );
    }
    for (final l in _langs) {
      store._rows(who, l, '-')?['GET $_p/me/passing-report'] = {
        'status': 200,
        'body': {'status': 'none', 'reportedAt': null},
      };
    }
    return (200, {'status': 'none', 'reportedAt': null});
  }

  /// As on the server, a passing report marks the person reported until
  /// staff verify it.
  Reply request(Json b) {
    if (b['kind'] == 'passing' &&
        subject != '-' &&
        _field('/me/family-view', 'passingStatus') == 'none') {
      final at = MockStore._now();
      _setBody(
        '/me/family-view',
        (_, old) => {
          ...?(old as Map?),
          'passingStatus': 'reported',
          'passingReportedAt': at,
        },
      );
    }
    return (
      201,
      {
        'id': newId('req'),
        'patientId': personId,
        'kind': b['kind'],
        'note': b['note'],
        'createdAt': MockStore._now(),
      },
    );
  }

  Reply disputePassing() {
    final status = subject == '-'
        ? _field('/me/passing-report', 'status')
        : _field('/me/family-view', 'passingStatus');
    if (status != 'verified' && status != 'disputed') {
      return (409, {'detail': 'not_verified'});
    }
    _setBody(
      '/me/family-view',
      (_, old) => {...?(old as Map?), 'passingStatus': 'disputed'},
    );
    _setBody(
      '/me/passing-report',
      (_, old) => {...?(old as Map?), 'status': 'disputed'},
    );
    return (200, {'status': 'disputed'});
  }

  /// The Living Will is the caller's own; nobody else's view records it.
  void _setLivingWill({bool? reported, String? openedAt}) {
    for (final l in _langs) {
      final rows = store._rows(who, l, '-');
      if (rows == null) continue;
      final old = (rows['GET $_p/me/living-will']?['body'] as Map?) ?? {};
      final opened = openedAt ?? old['openedAt'];
      final done = reported ?? old['status'] == 'user_reported_complete';
      rows['GET $_p/me/living-will'] = {
        'status': 200,
        'body': {
          'status': done
              ? 'user_reported_complete'
              : opened != null
              ? 'opened_official_site'
              : 'not_started',
          'openedAt': opened,
        },
      };
    }
  }

  Reply saveOrder(Json b) {
    final picks = (b['picks'] as Map? ?? const {}).cast<String, dynamic>();
    _setBody('/me/funeral-order', (l, old) {
      final vendors =
          (store._shared(l)[MockStore.key('$_p/funeral/vendors', {
                    'area': '${b['areaId']}',
                  })]
                  as Map?)?['body']
              as List? ??
          const [];
      return {
        ...?old as Map?,
        'patientId': _owner,
        'areaId': b['areaId'],
        'picks': picks,
        'vendors': {
          for (final e in picks.entries)
            e.key: vendors.firstWhere(
              (v) => (v as Map)['id'] == e.value,
              orElse: () => null,
            ),
        }..removeWhere((_, v) => v == null),
        'preferences': b['preferences'],
        'confirmedAt': null,
      };
    });
    return (200, _body('/me/funeral-order'));
  }

  Reply confirmOrder() {
    _setBody(
      '/me/funeral-order',
      (_, old) => {...?old as Map?, 'confirmedAt': MockStore._now()},
    );
    return (200, _body('/me/funeral-order'));
  }

  Reply bookTherapy(Json b) {
    final id = newId('tp');
    return add('/me/therapy-plans', (l) {
      final therapist =
          (store._shared(l)['GET $_p/therapists/${b['therapistId']}']
              as Map?)?['body'];
      return {
        ...b,
        'id': id,
        'patientId': _owner,
        'status': 'draft',
        'createdAt': MockStore._now(),
        'dates': b['dates'] ?? [],
        'therapist': therapist,
        'paymentRef': null,
        'partnerStatus': 'pending',
        'partnerNote': null,
        'confirmedAt': null,
      };
    });
  }

  Reply invite(Json b) {
    final id = newId('fm');
    final code = store._code();
    return add(
      '/me/family',
      (_) => {
        'role': 'member',
        'permissions': ['funeral', 'tasks'],
        ...b,
        'id': id,
        'patientId': _owner,
        'code': code,
        'codeExpiresAt': DateTime.now()
            .toUtc()
            .add(const Duration(days: 14))
            .toIso8601String(),
        'personId': null,
        'joined': false,
        'createdAt': MockStore._now(),
        'sharesWithMe': [],
      },
    );
  }

  Json _task(Json fields) => {
    ..._template('/me/tasks'),
    'detail': '',
    'category': 'other',
    'assignee': null,
    'helpersNeeded': 1,
    'helpers': <String>[],
    'dueOn': null,
    'place': '',
    'placeHidden': false,
    ...fields,
    'patientId': _owner,
    'status': 'todo',
    'fromChecklist': fields['fromChecklist'] ?? false,
    'createdBy': name,
    'doneBy': null,
    'doneAt': null,
    'createdAt': MockStore._now(),
  };

  Reply addTask(Json b) {
    final id = newId('task');
    return add('/me/tasks', (_) => _task({...b, 'id': id}));
  }

  Reply afterLoss() {
    final have = {
      for (final t in _body('/me/tasks', inLang: 'en') as List? ?? const [])
        (t as Map)['title'],
    };
    final steps = [
      for (final s in (store.data['afterLoss'] as List).cast<Json>())
        if (!have.contains((s['title'] as Map)['en'])) s,
    ];
    for (final s in steps) {
      final id = newId('task');
      final due = DateTime.now().toUtc().add(
        Duration(days: s['dueDays'] as int),
      );
      add(
        '/me/tasks',
        (l) => _task({
          'id': id,
          'title': MockStore.t(s['title'] as Map, l),
          'detail': MockStore.t(s['detail'] as Map, l),
          'category': s['category'],
          'dueOn': due.toIso8601String(),
          'fromChecklist': true,
        }),
      );
    }
    return (200, {'added': steps.length, 'tasks': _body('/me/tasks')});
  }

  Reply draftWishes() {
    final current = _body('/me/wishes') as Map?;
    return (200, {'wishes': current?['wishes'] ?? {}, 'source': 'rules'});
  }

  Reply approveWishes(Json b) {
    _setBody(
      '/me/wishes',
      (_, _) => {'wishes': b, 'approvedAt': MockStore._now()},
    );
    return (200, _body('/me/wishes'));
  }

  Reply memorial(Json b) {
    _setBody('/me/memorial', (_, old) => {...?old as Map?, ...b});
    return (200, _body('/me/memorial'));
  }

  Reply addMemory(Json b) {
    final memory = {
      'id': newId('mem'),
      'author': name,
      'text': b['text'],
      'at': MockStore._now(),
    };
    _setBody('/me/memorial', (_, old) {
      final m = (old as Map?) ?? {};
      return {
        ...m,
        'memories': [...(m['memories'] as List? ?? const []), memory],
      };
    });
    return (201, memory);
  }

  Reply removeMemory(String id) {
    _setBody('/me/memorial', (_, old) {
      final m = (old as Map?) ?? {};
      return {
        ...m,
        'memories': [
          for (final x in m['memories'] as List? ?? const [])
            if ((x as Map)['id'] != id) x,
        ],
      };
    });
    return (204, null);
  }

  /// A claim on one of the owner's policies; its checklist becomes tasks.
  Reply startClaim(Json b) {
    final policy = (_body('/me/policies') as List? ?? const [])
        .cast<Map>()
        .where((p) => p['id'] == b['policyId'])
        .firstOrNull;
    if (policy == null) return (404, {'detail': 'policy_not_found'});
    final steps =
        ((store.data['checklists'] as Json)[b['kind']] as List?)
            ?.cast<Json>() ??
        const [];
    final ids = [for (final _ in steps) newId('task')];
    final assignee = subject == '-' ? 'patient' : null;
    Json taskFor(int i, String l) => _task({
      'id': ids[i],
      'title': MockStore.t(steps[i]['title'] as Map, l),
      'detail': MockStore.t(steps[i]['detail'] as Map, l),
      'category': 'claim',
      'assignee': assignee,
      'dueOn': DateTime.now()
          .toUtc()
          .add(Duration(days: steps[i]['dueDays'] as int))
          .toIso8601String(),
      'fromChecklist': true,
    });
    for (var i = 0; i < steps.length; i++) {
      add('/me/tasks', (l) => taskFor(i, l));
    }
    final id = newId('clm');
    return add(
      '/me/claims',
      (l) => {
        'id': id,
        'policyId': policy['id'],
        'policyName': (policy['product'] as String?)?.isNotEmpty == true
            ? policy['product']
            : policy['insurerName'],
        'insurerName': policy['insurerName'],
        'claimContact': policy['claimContact'],
        'claimInstructions': policy['claimInstructions'] ?? '',
        'claimantName': name,
        'kind': b['kind'],
        'status': 'preparing',
        'notes': b['notes'] ?? '',
        'helpRequested': false,
        'tasks': [for (var i = 0; i < steps.length; i++) taskFor(i, l)],
        'createdAt': MockStore._now(),
        'updatedAt': MockStore._now(),
      },
    );
  }

  /// A request to the insurer; for a loved one it waits for their consent,
  /// and shows on their own requests if they are a demo person.
  Reply ask(Json b) {
    final forSomeone = b['forPersonId'] as String?;
    if (forSomeone == null && b['consent'] != true) {
      return (422, {'detail': 'consent_required'});
    }
    final id = newId('inq');
    final subjectName = forSomeone == null
        ? name
        : store._nameOf(forSomeone) ?? '';
    Json build(String l, {required bool mine}) {
      final product =
          ((store._shared(l)['GET $_p/products'] as Map)['body'] as List)
              .cast<Map>()
              .firstWhere((p) => p['id'] == b['productId']);
      return {
        'id': id,
        'product': MockStore._copy(product),
        'insurerName': 'Demo Life Assurance',
        'kind': b['kind'] ?? 'consultation',
        'status': forSomeone == null ? 'sent' : 'awaiting_consent',
        'forSelf': forSomeone == null,
        'requesterName': name,
        'subjectName': subjectName,
        'awaitingMyConsent': !mine,
        'insurerNote': '',
        'policyId': null,
        'continueUrl': null,
        'createdAt': MockStore._now(),
        'updatedAt': MockStore._now(),
      };
    }

    final mine = add('/me/inquiries', (l) => build(l, mine: true));
    final theirs = forSomeone == null ? null : store.emailOf(forSomeone);
    if (theirs != null) {
      for (final l in _langs) {
        final hit = store._rows(theirs, l, '-')?['GET $_p/me/inquiries'];
        if (hit is Map && hit['body'] is List) {
          (hit['body'] as List).add(build(l, mine: false));
        }
      }
    }
    return mine;
  }
}
