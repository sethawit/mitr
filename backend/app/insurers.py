"""Insurers people can pick from. A mock directory until partners onboard
(ticket 11); claim contacts are fictional."""

INSURERS = [
    {
        "id": "ins_demo_life",
        "name": "Demo Life Assurance",
        "claimPhone": "02-000-1111",
        "claimEmail": "claims@demolife.example",
        "demo": True,
    },
    {
        "id": "ins_sabai",
        "name": "Sabai Health Insurance (demo)",
        "claimPhone": "02-000-2222",
        "claimEmail": "claims@sabai.example",
        "demo": True,
    },
    {
        "id": "ins_ruamjai",
        "name": "Ruamjai Life (demo)",
        "claimPhone": "02-000-3333",
        "claimEmail": "help@ruamjai.example",
        "demo": True,
    },
]

BY_ID = {i["id"]: i for i in INSURERS}
