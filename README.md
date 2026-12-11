## `uuid-from-hex`

A UUID read back from its hex (e.g. `Acadia.Uuid.fromHex urlID`)
isn't `==` to the same UUID decoded from the database. `fromHex` (and
`fromBase64`) put its four 32-bit words together with `Bitwise.or` and
`shiftLeftBy`, which give signed `Int`s in JavaScript, where `decode` reads
them with `unsignedInt32`. A word whose first hex digit is 8 or more is
negative one way and positive the other.

```sh
acadia make --gen-elm=gen
elm-test
```

The fuzzer shrinks it to one word of 0x80000000. In an app, an ID from a URL
then compares unequal to the database's, quietly, though the database finds
it, as it compares bytes. Expected: `fromHex` and `fromBase64` make each word
unsigned (`shiftRightZfBy 0`), as `decode` does.
