module Repro exposing (ThingID(..),Thing,addThing,findThing)

import Acadia.Bytes.Decode as D
import Acadia.Bytes.Encode as E
import Acadia.Float32 as Float32
import Acadia.Float64 as Float64
import Acadia.Int8 as Int8
import Acadia.Int16 as Int16
import Acadia.Int32 as Int32
import Acadia.Int64 as Int64
import Acadia.Password as Password
import Acadia.Time as Time
import Acadia.Transaction
import Acadia.UInt8 as UInt8
import Acadia.UInt16 as UInt16
import Acadia.UInt32 as UInt32
import Acadia.UInt64 as UInt64
import Acadia.Uuid as Uuid

type alias Thing =
  { id : ThingID }

type ThingID =
  ThingID Uuid.Uuid

e_ARG_0 =
  \(ThingID u) -> E.sequence [E.uint32BE (UInt32.fromInt 16),E.uuid u]

d_ARG_1 =
  D.andThen (\n -> if Int32.toInt n < 1 then D.fail else d_VARIANT_0 (UInt32.fromInt (Int32.toInt n))) D.int32BE

d_ARG_0 =
  D.map (\v -> ThingID v) (D.andThen (\n -> if Int32.toInt n /= 16 then D.fail else D.uuid) D.int32BE)

d_VARIANT_0 =
  \size -> D.andThen (\tag -> 
  case UInt8.toInt tag of
    0 -> if UInt32.toInt size /= 17 then D.fail else D.andThen (\x_0_0 -> D.succeed (Maybe.Just (ThingID x_0_0))) D.uuid
    1 -> if UInt32.toInt size /= 1 then D.fail else D.succeed Maybe.Nothing
    _ -> D.fail) D.uint8

addThing : Acadia.Transaction.Transaction ThingID
addThing =
  Acadia.Transaction.Transaction (E.sequence [E.uint32BE (UInt32.fromInt 0),E.uint32BE (UInt32.fromInt 0)]) d_ARG_0

findThing : ThingID -> Acadia.Transaction.Transaction (Maybe.Maybe ThingID)
findThing =
  \v0 -> Acadia.Transaction.Transaction (E.sequence [E.uint32BE (UInt32.fromInt 0),E.uint32BE (UInt32.fromInt 1),e_ARG_0 v0]) d_ARG_1

