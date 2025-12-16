module Evergreen.V1.Types exposing (..)

import Browser
import Browser.Navigation
import Dict
import Url


type alias FrontendModel =
    { key : Browser.Navigation.Key
    , stepData : Dict.Dict String Int
    }


type alias BackendModel =
    { stepData : Dict.Dict String Int
    }


type FrontendMsg
    = UrlClicked Browser.UrlRequest
    | UrlChanged Url.Url
    | NoOpFrontendMsg


type ToBackend
    = RequestAllStepData
    | NoOpToBackend


type BackendMsg
    = NoOpBackendMsg


type ToFrontend
    = AllStepData (Dict.Dict String Int)
    | NewStepEntry String Int
    | NoOpToFrontend
