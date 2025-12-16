module Types exposing (..)

{-
   ╔═══════════════════════════════════════════════════════════════════════════╗
   ║                         STEP TRACKING CALENDAR                            ║
   ║                                                                           ║
   ║  This app receives step count data from an iOS Shortcut and displays      ║
   ║  it in a calendar view. Days with 10,000+ steps get a 🔥 emoji!           ║
   ╚═══════════════════════════════════════════════════════════════════════════╝
-}

import Browser exposing (UrlRequest)
import Browser.Navigation exposing (Key)
import Dict exposing (Dict)
import Url exposing (Url)



{-
   ┌───────────────────────────────────────────────────────────────────────────┐
   │                          STEP ENTRY                                       │
   │                                                                           │
   │  A single day's step count. The "date" is stored as "YYYY-MM-DD" string   │
   │  for simplicity (e.g., "2024-12-15").                                     │
   └───────────────────────────────────────────────────────────────────────────┘
-}


type alias StepEntry =
    { date : String

    -- ^ The date in "YYYY-MM-DD" format
    , steps : Int

    -- ^ Number of steps walked that day
    }



{-
   ┌───────────────────────────────────────────────────────────────────────────┐
   │                          FRONTEND MODEL                                   │
   │                                                                           │
   │  What the user's browser remembers.                                       │
   └───────────────────────────────────────────────────────────────────────────┘
-}


type alias FrontendModel =
    { key : Key

    -- ^ Browser navigation key (internal use)
    , stepData : Dict String Int

    -- ^ All step data, keyed by date string "YYYY-MM-DD"
    --   Example: Dict.fromList [ ("2024-12-15", 12500), ("2024-12-14", 8200) ]
    }



{-
   ┌───────────────────────────────────────────────────────────────────────────┐
   │                          BACKEND MODEL                                    │
   │                                                                           │
   │  What the server remembers. This persists even when no one is connected!  │
   └───────────────────────────────────────────────────────────────────────────┘
-}


type alias BackendModel =
    { stepData : Dict String Int

    -- ^ All step entries, keyed by date
    --   This is the "source of truth" for everyone's step data
    }



{-
   ┌───────────────────────────────────────────────────────────────────────────┐
   │                          MESSAGES                                         │
   └───────────────────────────────────────────────────────────────────────────┘
-}


type FrontendMsg
    = UrlClicked UrlRequest
    | UrlChanged Url
    | NoOpFrontendMsg


type ToBackend
    = RequestAllStepData
      -- ^ When a user connects, ask the server for all step data
    | NoOpToBackend


type BackendMsg
    = NoOpBackendMsg


type ToFrontend
    = AllStepData (Dict String Int)
      -- ^ Server sends all step data to a newly connected client
    | NewStepEntry String Int
      -- ^ Server broadcasts a new step entry to all connected clients
      --   (date, steps)
    | NoOpToFrontend
