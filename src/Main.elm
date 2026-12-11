port module Main exposing (main)

{-| Adds a thing, writes its ID as hex (as an ID in a URL is), reads it back
with `Acadia.Uuid.fromHex`, and compares the two: in Elm, then in the
database
-}

import Acadia.Transaction
import Acadia.Uuid
import Base64
import Bytes.Decode
import Bytes.Encode
import Repro


port send : { name : String, body : String } -> Cmd msg


port receive : ({ status : Int, body : String } -> msg) -> Sub msg


type Model
    = Adding
    | Finding Repro.ThingID (Acadia.Transaction.Transaction (Maybe Repro.ThingID))
    | Done


body : Acadia.Transaction.Transaction a -> String
body (Acadia.Transaction.Transaction encoder _) =
    Maybe.withDefault "" (Base64.fromBytes (Bytes.Encode.encode encoder))


answer : Acadia.Transaction.Transaction a -> { status : Int, body : String } -> Maybe a
answer (Acadia.Transaction.Transaction _ decoder) received =
    if received.status == 200 then
        Base64.toBytes received.body |> Maybe.andThen (Bytes.Decode.decode decoder)

    else
        Nothing


main : Program () Model { status : Int, body : String }
main =
    Platform.worker
        { init = \() -> ( Adding, send { name = "addThing", body = body Repro.addThing } )
        , update =
            \received model ->
                case model of
                    Adding ->
                        case answer Repro.addThing received of
                            Just (Repro.ThingID added) ->
                                let
                                    hex : String
                                    hex =
                                        Acadia.Uuid.toHex added

                                    parsed : Maybe Acadia.Uuid.Uuid
                                    parsed =
                                        Acadia.Uuid.fromHex hex

                                    _ =
                                        Debug.log "added" hex

                                    _ =
                                        Debug.log "toHex of the parsed one" (Maybe.map Acadia.Uuid.toHex parsed)

                                    _ =
                                        Debug.log "parsed == added" (parsed == Just added)

                                    _ =
                                        Debug.log "added, as Elm keeps it" added

                                    _ =
                                        Debug.log "parsed, as Elm keeps it" parsed
                                in
                                case parsed of
                                    Just id ->
                                        let
                                            query : Acadia.Transaction.Transaction (Maybe Repro.ThingID)
                                            query =
                                                Repro.findThing (Repro.ThingID id)
                                        in
                                        ( Finding (Repro.ThingID added) query, send { name = "findThing", body = body query } )

                                    Nothing ->
                                        ( Done, Cmd.none )

                            Nothing ->
                                let
                                    _ =
                                        Debug.log "addThing failed" received.status
                                in
                                ( Done, Cmd.none )

                    Finding added query ->
                        let
                            found : Maybe (Maybe Repro.ThingID)
                            found =
                                answer query received

                            _ =
                                Debug.log "findThing parsed (the database compares them as the same)" (Maybe.map (Maybe.map (\(Repro.ThingID id) -> Acadia.Uuid.toHex id)) found)

                            _ =
                                Debug.log "the database's answer == added" (Maybe.andThen identity found == Just added)
                        in
                        ( Done, Cmd.none )

                    Done ->
                        ( Done, Cmd.none )
        , subscriptions = \_ -> receive identity
        }
