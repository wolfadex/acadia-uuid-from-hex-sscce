module UuidFromHex exposing (suite)

{-| A UUID as the database sends it (its 16 bytes, read with `Acadia.Uuid.decode`)
should be `==` to itself read back from its hex or base 64. It isn't once any
of its 32-bit words is 0x80000000 or more: `decode` reads them unsigned,
`fromHex` and `fromBase64` make them signed.
-}

import Acadia.Uuid
import Bytes
import Bytes.Decode
import Bytes.Encode
import Expect
import Fuzz exposing (Fuzzer)
import Test exposing (Test)


suite : Test
suite =
    Test.describe "Acadia.Uuid"
        [ Test.fuzz fromDatabase "fromHex (toHex uuid) == Just `uuid" <|
            \uuid ->
                Acadia.Uuid.fromHex (Acadia.Uuid.toHex uuid)
                    |> Expect.equal (Just uuid)
        , Test.fuzz fromDatabase "fromBase64 (toBase64 uuid) == Just uuid" <|
            \uuid ->
                Acadia.Uuid.fromBase64 (Acadia.Uuid.toBase64 uuid)
                    |> Expect.equal (Just uuid)
        , Test.test "a version 4 UUID" <|
            \() ->
                let
                    hex : String
                    hex =
                        "8A28C07C-4658-4C39-883F-46D2129CFA2C"
                in
                Acadia.Uuid.fromHex hex
                    |> Expect.equal (decoded [ 0x8A28C07C, 0x46584C39, 0x883F46D2, 0x129CFA2C ])
        ]


{-| Any UUID, as the database sends it: four words from 0 to 2^32 - 1
-}
fromDatabase : Fuzzer Acadia.Uuid.Uuid
fromDatabase =
    Fuzz.map4 (\a b c d -> decoded [ a, b, c, d ]) word word word word
        |> Fuzz.filterMap identity


word : Fuzzer Int
word =
    Fuzz.oneOf [ Fuzz.intRange 0 0x7FFFFFFF, Fuzz.intRange 0x80000000 0xFFFFFFFF ]


decoded : List Int -> Maybe Acadia.Uuid.Uuid
decoded words =
    Bytes.Encode.sequence (List.map (Bytes.Encode.unsignedInt32 Bytes.BE) words)
        |> Bytes.Encode.encode
        |> Bytes.Decode.decode Acadia.Uuid.decode
