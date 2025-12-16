module Frontend exposing (..)

{-
   ╔═══════════════════════════════════════════════════════════════════════════╗
   ║                         STEP TRACKING CALENDAR                            ║
   ║                                                                           ║
   ║  Displays your daily step counts in a calendar view.                      ║
   ║  Days with 10,000+ steps get a 🔥 emoji!                                  ║
   ╚═══════════════════════════════════════════════════════════════════════════╝
-}

import Browser exposing (UrlRequest(..))
import Browser.Navigation as Nav
import Dict exposing (Dict)
import Html exposing (Html, div, h1, h2, p, span, text)
import Html.Attributes exposing (style)
import Lamdera
import Types exposing (..)
import Url


type alias Model =
    FrontendModel


app =
    Lamdera.frontend
        { init = init
        , onUrlRequest = UrlClicked
        , onUrlChange = UrlChanged
        , update = update
        , updateFromBackend = updateFromBackend
        , subscriptions = \_ -> Sub.none
        , view = view
        }


init : Url.Url -> Nav.Key -> ( Model, Cmd FrontendMsg )
init url key =
    ( { key = key
      , stepData = Dict.empty
      }
    , Lamdera.sendToBackend RequestAllStepData
    )


update : FrontendMsg -> Model -> ( Model, Cmd FrontendMsg )
update msg model =
    case msg of
        UrlClicked urlRequest ->
            case urlRequest of
                Internal url ->
                    ( model, Nav.pushUrl model.key (Url.toString url) )

                External url ->
                    ( model, Nav.load url )

        UrlChanged _ ->
            ( model, Cmd.none )

        NoOpFrontendMsg ->
            ( model, Cmd.none )


updateFromBackend : ToFrontend -> Model -> ( Model, Cmd FrontendMsg )
updateFromBackend msg model =
    case msg of
        AllStepData stepData ->
            ( { model | stepData = stepData }, Cmd.none )

        NewStepEntry date steps ->
            ( { model | stepData = Dict.insert date steps model.stepData }, Cmd.none )

        NoOpToFrontend ->
            ( model, Cmd.none )


view : Model -> Browser.Document FrontendMsg
view model =
    { title = "🚶 Step Tracker"
    , body =
        [ div
            [ style "max-width" "800px"
            , style "margin" "0 auto"
            , style "padding" "40px 20px"
            , style "font-family" "system-ui, -apple-system, sans-serif"
            ]
            [ h1
                [ style "color" "#2c3e50"
                , style "text-align" "center"
                ]
                [ text "🚶 Step Tracking Calendar" ]
            , p
                [ style "color" "#7f8c8d"
                , style "text-align" "center"
                , style "margin-bottom" "30px"
                ]
                [ text "Days with 10,000+ steps get a 🔥" ]
            , viewCalendar model.stepData
            , viewRecentEntries model.stepData
            ]
        ]
    }



{-
   Display step entries as a simple list (we'll make this a proper calendar later)
-}


viewCalendar : Dict String Int -> Html FrontendMsg
viewCalendar stepData =
    let
        sortedEntries =
            stepData
                |> Dict.toList
                |> List.sortBy Tuple.first
                |> List.reverse
    in
    if List.isEmpty sortedEntries then
        div
            [ style "text-align" "center"
            , style "padding" "60px 20px"
            , style "background-color" "#f8f9fa"
            , style "border-radius" "12px"
            , style "color" "#95a5a6"
            ]
            [ p [ style "font-size" "48px", style "margin" "0" ] [ text "📱" ]
            , p [ style "margin-top" "20px" ] [ text "No step data yet!" ]
            , p [ style "font-size" "14px" ]
                [ text "Use the cURL command or iOS Shortcut to add steps." ]
            ]

    else
        div
            [ style "display" "grid"
            , style "grid-template-columns" "repeat(auto-fill, minmax(140px, 1fr))"
            , style "gap" "12px"
            ]
            (List.map viewDayCard sortedEntries)


viewDayCard : ( String, Int ) -> Html FrontendMsg
viewDayCard ( date, steps ) =
    let
        isGoalMet =
            steps >= 10000

        bgColor =
            if isGoalMet then
                "#e8f5e9"

            else
                "#fff"

        borderColor =
            if isGoalMet then
                "#4caf50"

            else
                "#e0e0e0"

        emoji =
            if isGoalMet then
                "🔥"

            else
                ""
    in
    div
        [ style "background-color" bgColor
        , style "border" ("2px solid " ++ borderColor)
        , style "border-radius" "12px"
        , style "padding" "16px"
        , style "text-align" "center"
        ]
        [ div
            [ style "font-size" "14px"
            , style "color" "#7f8c8d"
            , style "margin-bottom" "8px"
            ]
            [ text (formatDate date) ]
        , div
            [ style "font-size" "24px"
            , style "font-weight" "bold"
            , style "color" "#2c3e50"
            ]
            [ text (formatSteps steps ++ " " ++ emoji) ]
        , div
            [ style "font-size" "12px"
            , style "color" "#95a5a6"
            , style "margin-top" "4px"
            ]
            [ text "steps" ]
        ]



{-
   Format a date string nicely (e.g., "2024-12-15" → "Dec 15")
-}


formatDate : String -> String
formatDate dateStr =
    case String.split "-" dateStr of
        [ _, month, day ] ->
            let
                monthName =
                    case month of
                        "01" ->
                            "Jan"

                        "02" ->
                            "Feb"

                        "03" ->
                            "Mar"

                        "04" ->
                            "Apr"

                        "05" ->
                            "May"

                        "06" ->
                            "Jun"

                        "07" ->
                            "Jul"

                        "08" ->
                            "Aug"

                        "09" ->
                            "Sep"

                        "10" ->
                            "Oct"

                        "11" ->
                            "Nov"

                        "12" ->
                            "Dec"

                        _ ->
                            month

                dayNum =
                    String.toInt day |> Maybe.withDefault 0 |> String.fromInt
            in
            monthName ++ " " ++ dayNum

        _ ->
            dateStr



{-
   Format step count with commas (e.g., 12500 → "12,500")
-}


formatSteps : Int -> String
formatSteps steps =
    let
        str =
            String.fromInt steps

        len =
            String.length str
    in
    if len > 3 then
        String.left (len - 3) str ++ "," ++ String.right 3 str

    else
        str



{-
   Show a summary of recent entries
-}


viewRecentEntries : Dict String Int -> Html FrontendMsg
viewRecentEntries stepData =
    let
        entries =
            Dict.toList stepData

        totalSteps =
            List.foldl (\( _, s ) acc -> acc + s) 0 entries

        daysOver10k =
            List.filter (\( _, s ) -> s >= 10000) entries |> List.length
    in
    if List.isEmpty entries then
        text ""

    else
        div
            [ style "margin-top" "30px"
            , style "padding" "20px"
            , style "background-color" "#f8f9fa"
            , style "border-radius" "12px"
            ]
            [ h2
                [ style "font-size" "16px"
                , style "color" "#7f8c8d"
                , style "margin" "0 0 15px 0"
                ]
                [ text "📊 Summary" ]
            , div [ style "display" "flex", style "gap" "30px" ]
                [ div []
                    [ div [ style "font-size" "24px", style "font-weight" "bold", style "color" "#2c3e50" ]
                        [ text (String.fromInt (List.length entries)) ]
                    , div [ style "font-size" "12px", style "color" "#95a5a6" ] [ text "days tracked" ]
                    ]
                , div []
                    [ div [ style "font-size" "24px", style "font-weight" "bold", style "color" "#2c3e50" ]
                        [ text (formatSteps totalSteps) ]
                    , div [ style "font-size" "12px", style "color" "#95a5a6" ] [ text "total steps" ]
                    ]
                , div []
                    [ div [ style "font-size" "24px", style "font-weight" "bold", style "color" "#4caf50" ]
                        [ text (String.fromInt daysOver10k ++ " 🔥") ]
                    , div [ style "font-size" "12px", style "color" "#95a5a6" ] [ text "goal days" ]
                    ]
                ]
            ]
