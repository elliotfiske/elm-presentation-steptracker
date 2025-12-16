module RPC exposing (..)

import Dict
import Http
import Json.Decode as D
import Json.Encode as Json
import Lamdera exposing (SessionId)
import LamderaRPC exposing (..)
import Types exposing (BackendModel, BackendMsg, ToFrontend(..))


lamdera_handleEndpoints : Json.Value -> HttpRequest -> BackendModel -> ( LamderaRPC.RPCResult, BackendModel, Cmd BackendMsg )
lamdera_handleEndpoints reqRaw req model =
    case req.endpoint of
        "add-steps" ->
            LamderaRPC.handleEndpointJson addSteps req model

        _ ->
            ( LamderaRPC.failWith LamderaRPC.StatusNotFound "Endpoint not found", model, Cmd.none )


addSteps : SessionId -> BackendModel -> Headers -> Json.Value -> ( Result Http.Error Json.Value, BackendModel, Cmd BackendMsg )
addSteps sessionId model headers json =
    case D.decodeValue stepEntryDecoder json of
        Ok { date, steps } ->
            let
                newStepData =
                    Dict.insert date steps model.stepData

                newModel =
                    { model | stepData = newStepData }
            in
            ( Ok <| Json.object [ ( "status", Json.string "ok" ), ( "date", Json.string date ), ( "steps", Json.int steps ) ]
            , newModel
            , Lamdera.broadcast (NewStepEntry date steps)
            )

        Err decodeError ->
            ( Ok <|
                Json.object
                    [ ( "status", Json.string "error" )
                    , ( "message", Json.string (D.errorToString decodeError) )
                    ]
            , model
            , Cmd.none
            )


stepEntryDecoder : D.Decoder { date : String, steps : Int }
stepEntryDecoder =
    D.map2 (\date steps -> { date = date, steps = steps })
        (D.field "date" D.string)
        (D.field "steps" D.int)
