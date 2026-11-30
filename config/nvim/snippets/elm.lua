return {
  { prefix = 'el',  body = 'Html.$0 [ HA.class "_" ] [ _ ]' },
  { prefix = 'let', body = 'let $0 = _ in' },
  { prefix = 'if',  body = 'if $0 then True else False' },
  { prefix = '###', body = { '-------------------------------------------------', '-- $0', '-------------------------------------------------' } },
}
