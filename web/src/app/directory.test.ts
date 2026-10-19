import { describe, expect, it } from 'vitest'
import { bilingual, linesToList, listToLines, parseLocation } from './directory'

describe('parseLocation', () => {
  it('reads a pasted pair or a Google Maps link', () => {
    expect(parseLocation('13.7563, 100.5018')).toEqual({ lat: 13.7563, lng: 100.5018 })
    expect(parseLocation('https://www.google.com/maps/place/x/@13.7525,100.4856,17z')).toEqual({
      lat: 13.7525,
      lng: 100.4856,
    })
    expect(parseLocation('https://maps.google.com/?q=13.76,100.47')).toEqual({ lat: 13.76, lng: 100.47 })
  })

  it('refuses text without a valid pair', () => {
    expect(parseLocation('Bangkok Noi')).toBeNull()
    expect(parseLocation('95.1, 100.2')).toBeNull()
  })
})

describe('bilingual lists', () => {
  it('pairs lines by position and drops blank Thai lines', () => {
    expect(linesToList('ปริญญาตรี\n\nปริญญาโท', 'BA\n\nMA')).toEqual([
      { th: 'ปริญญาตรี', en: 'BA' },
      { th: 'ปริญญาโท', en: 'MA' },
    ])
    expect(linesToList('การบำบัดด้วยการเล่น', '')).toEqual([{ th: 'การบำบัดด้วยการเล่น' }])
  })

  it('round-trips through the editor text', () => {
    const list = [{ th: 'ก', en: 'A' }, { th: 'ข' }]
    const { th, en } = listToLines(list)
    expect(linesToList(th, en)).toEqual(list)
  })

  it('leaves English out when empty', () => {
    expect(bilingual(' วัดระฆัง ', '  ')).toEqual({ th: 'วัดระฆัง' })
  })
})
