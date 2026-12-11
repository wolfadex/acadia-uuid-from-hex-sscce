## `uuid-from-hex`

A UUID read back from its hex (`Acadia.Uuid.fromHex`, as an ID in a URL is)
isn't `==` to the same UUID decoded from the database. `fromHex` (and
`fromBase64`) put its four 32-bit words together with `Bitwise.or` and
`shiftLeftBy`, which give signed `Int`s in JavaScript, where `decode` reads
them with `unsignedInt32`. A word whose first hex digit is 8 or more is
negative one way and positive the other. Every version 4 UUID has one: its
fourth group starts with the variant (8 to b).

```sh
acadia make --gen-elm=gen
elm make src/Main.elm --output elm.js && mv elm.js elm.cjs
acadia serve --socket=localhost:9179 &
node run.cjs 9179
```

Prints (the UUID is random each time):

```
added: "8A28C07C-4658-4C39-883F-46D2129CFA2C"
toHex of the parsed one: Just "8A28C07C-4658-4C39-883F-46D2129CFA2C"
parsed == added: False                                     <- expected True
added, as Elm keeps it: Uuid 2317926524 1180191801 2285848274 312277548
parsed, as Elm keeps it: Just (Uuid -1977040772 1180191801 -2009119022 312277548)
findThing parsed (the database compares them as the same): Just (Just "8A28C07C-4658-4C39-883F-46D2129CFA2C")
the database's answer == added: True
```

The database finds the parsed one, as it compares bytes. Expected: `fromHex`
and `fromBase64` make each word unsigned (`shiftRightZfBy 0`), as `decode`
does, so an ID from a URL compares equal to the database's, in a `List.member`
or a `Dict` key too.