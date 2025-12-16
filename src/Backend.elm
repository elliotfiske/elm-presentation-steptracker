module Backend exposing (..)

{-
   ╔═══════════════════════════════════════════════════════════════════════════╗
   ║                            BACKEND.ELM                                    ║
   ║                                                                           ║
   ║  This file runs on the SERVER, not in the user's browser.                 ║
   ║                                                                           ║
   ║  THE DATA PIPELINE:                                                       ║
   ║                                                                           ║
   ║    iOS Shortcut                                                           ║
   ║         │                                                                 ║
   ║         │  HTTP POST to /_r/add-steps                                     ║
   ║         ▼                                                                 ║
   ║    RPC.elm (receives the request)                                         ║
   ║         │                                                                 ║
   ║         │  Updates BackendModel                                           ║
   ║         │  Broadcasts to all clients                                      ║
   ║         ▼                                                                 ║
   ║    All connected browsers see the new step data!                          ║
   ║                                                                           ║
   ╚═══════════════════════════════════════════════════════════════════════════╝
-}

import Dict
import Lamdera exposing (ClientId, SessionId)
import Types exposing (..)


type alias Model =
    BackendModel



{-
   ┌───────────────────────────────────────────────────────────────────────────┐
   │                              APP SETUP                                    │
   │                                                                           │
   │  This tells Lamdera how our backend works:                                │
   │  - init: Starting state when server boots up                              │
   │  - update: Handle server-side events                                      │
   │  - updateFromFrontend: Handle messages from users' browsers               │
   │  - subscriptions: Listen for time-based or external events                │
   └───────────────────────────────────────────────────────────────────────────┘
-}


app =
    Lamdera.backend
        { init = init
        , update = update
        , updateFromFrontend = updateFromFrontend
        , subscriptions = \_ -> Sub.none
        }



{-
   ┌───────────────────────────────────────────────────────────────────────────┐
   │                              INIT                                         │
   │                                                                           │
   │  The starting state of the SERVER.                                        │
   │  We begin with an empty dictionary of step data.                          │
   │                                                                           │
   │  This only runs once — when the server first starts.                      │
   │  After that, Lamdera persists the model automatically!                    │
   └───────────────────────────────────────────────────────────────────────────┘
-}


init : ( Model, Cmd BackendMsg )
init =
    ( { stepData = Dict.empty }
    , Cmd.none
    )



{-
   ┌───────────────────────────────────────────────────────────────────────────┐
   │                              UPDATE                                       │
   │                                                                           │
   │  Handle events that happen ON the server itself.                          │
   │  (Timers, external API responses, etc.)                                   │
   │                                                                           │
   │  For this app, most of the action happens in RPC.elm                      │
   │  when we receive step data from the iOS Shortcut.                         │
   └───────────────────────────────────────────────────────────────────────────┘
-}


update : BackendMsg -> Model -> ( Model, Cmd BackendMsg )
update msg model =
    case msg of
        NoOpBackendMsg ->
            ( model, Cmd.none )



{-
   ┌───────────────────────────────────────────────────────────────────────────┐
   │                          UPDATE FROM FRONTEND                             │
   │                                                                           │
   │  When a user's browser sends us a message, it arrives here!               │
   │                                                                           │
   │  RequestAllStepData:                                                      │
   │    A new user connected and wants to see all the step data.               │
   │    We send them everything we have stored.                                │
   │                                                                           │
   │    Browser  ────── "Give me all step data" ──────►  Server                │
   │    Browser  ◄───── AllStepData { ... } ───────────  Server                │
   │                                                                           │
   └───────────────────────────────────────────────────────────────────────────┘
-}


updateFromFrontend : SessionId -> ClientId -> ToBackend -> Model -> ( Model, Cmd BackendMsg )
updateFromFrontend sessionId clientId msg model =
    case msg of
        RequestAllStepData ->
            -- Send all step data to this specific client
            ( model
            , Lamdera.sendToFrontend clientId (AllStepData model.stepData)
            )

        NoOpToBackend ->
            ( model, Cmd.none )
