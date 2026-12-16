
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:description |) (:init-fn 'app.client/main!) (:mode :js) (:reload-fn 'app.client/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |recollect/ |respo-ui.calcit/ |ws-edn.calcit/ |cumulo-util.calcit/ |respo-message.calcit/ |cumulo-reel.calcit/ |alerts.calcit/ |bisection-key/ |respo-feather.calcit/ |respo-markdown.calcit/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
    :server $ {} (:description |) (:init-fn 'app.server/main!) (:mode :native) (:reload-fn 'app.server/reload!) (:target :native)
      :feature-policy $ {}
      :modules $ [] |recollect/ |cumulo-util.calcit/ |cumulo-reel.calcit/ |bisection-key/ |calcit.std/ |calcit-wss/
      :type-slots $ {}
    :wasi-host $ {} (:description |) (:init-fn 'app.wasi-host/main!) (:mode :native) (:reload-fn 'app.wasi-host/reload!) (:target :native)
      :feature-policy $ {}
      :modules $ [] |calcit-wss/ |calcit.std/
      :type-slots $ {}
    :wasi-server $ {} (:description |) (:init-fn 'app.wasi-server/main!) (:mode :native) (:reload-fn 'app.wasi-server/reload!) (:target :wasm)
      :feature-policy $ {}
      :modules $ [] |recollect/ |calcit.std/ |cumulo-reel.calcit/ |calcit-wss/ |bisection-key/
      :type-slots $ {}
  :files $ {}
    'app.client $ %{} 'FileEntry
      :defs $ {}
        '*states $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *states
            {} $ :states $ {}
              :cursor $ []
          :examples $ []
          :schema $ quote $ Ref (Map Tag respo.schema/StateValue)
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store None
          :examples $ []
          :schema $ quote $ Ref
            Option $ Map Tag schema/WireData
        '*store-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store-twig None
          :examples $ []
          :schema $ quote $ Ref (Option edn-diff/TwigVal)
        'connect! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect! ()
            let
                location $ location-snapshot
                parse-url $ js-cast url-parse $ Fn String Bool (-> JsObject) (:features :js-ffi)
                url-obj $ parse-url (location :href) true
                query $ contract/object-field "|connection URL" url-obj |query
                raw-host $ contract/object-field "|connection query" query |host
                raw-port $ contract/object-field "|connection query" query |port
                host $ if (js-present? raw-host) (contract/expect-string "|connection query host" raw-host) (location :hostname)
                port $ if (js-present? raw-port) (contract/expect-string "|connection query port" raw-port)
                  str $ :port config/site
                opened $ fn (event) (simulate-login!) &unit
                closed $ fn (event) (reset! *store-twig None) (reset! *store None) (render-app!) (js/console.error |Disconnected) &unit
              ws-edn.client/ws-connect-typed! (str |ws:// host |: port)
                ws-edn.client/ClientConfig :retry-base-ms None :retry-max-ms None :retry-jitter None :heartbeat-timeout-ms None :class-mapper $ {}
                ws-edn.client/ClientCallbacks :on-open (Some opened) :on-close (Some closed) :on-error None :on-data $ Some on-server-data
          :examples $ []
          :schema $ quote $ Fn (-> ws-edn.client/WsClient) (:features :io :js-ffi :state)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (action)
            when
              and config/dev? $ match action
                (:states _ _) false
                _ true
              println |Dispatch action
            match action
              (:states cursor state)
                do
                  reset! *states $ update-states @*states cursor state
                  render-app!
              (:effect/connect) (connect!)
              _ $ match (encode-op-payload action)
                (:some payload)
                  ws-send! $ {} (:kind :op)
                    :op $ &enum:nth action 0
                    :data payload
                (:none)
                  ws-send! $ {} (:kind :op)
                    :op $ &enum:nth action 0
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'encode-op-payload $ %{} 'CodeEntry
          :doc "|Encode the existing wire payload. The WebSocket boundary converts None to legacy nil."
          :code $ quote $ defn encode-op-payload (action)
            match action
              (:session/remove-message id)
                Some $ assert-type
                  {} $ :id id
                  , schema/OpPayload
              (:article/title edit)
                Some $ assert-type
                  {}
                    :id $ :id edit
                    :title $ :title edit
                  , schema/OpPayload
              (:paragraph/content edit)
                Some $ assert-type
                  {}
                    :id $ :id edit
                    :time $ :time edit
                    :text $ :text edit
                  , schema/OpPayload
              (:states _ _) None
              (:effect/connect) None
              (:session/connect) None
              (:session/disconnect) None
              (:session/view-article value)
                Some $ assert-type value schema/OpPayload
              (:user/log-in value)
                Some $ assert-type value schema/OpPayload
              (:user/sign-up value)
                Some $ assert-type value schema/OpPayload
              (:user/log-out) None
              (:router/change value)
                Some $ assert-type value schema/OpPayload
              (:paragraph/prepend) None
              (:paragraph/append-to value)
                Some $ assert-type value schema/OpPayload
              (:paragraph/remove value)
                Some $ assert-type value schema/OpPayload
              (:paragraph/move value)
                Some $ assert-type value schema/OpPayload
              (:paragraph/edit value)
                Some $ assert-type value schema/OpPayload
              (:paragraph/finish-editing value)
                Some $ assert-type value schema/OpPayload
              (:article/create value)
                Some $ assert-type value schema/OpPayload
              (:article/remove-one value)
                Some $ assert-type value schema/OpPayload
          :examples $ []
          :schema $ quote $ Fn schema/Op
            -> $ Option schema/OpPayload
          :tests $ [] $ %{} 'TestEntry (:name |first-param-or-nil)
            :code $ quote $ do
              assert= |a $ app.decode/optional-wire $ encode-op-payload (app.schema/Op :paragraph/append-to |a)
              assert= None $ app.decode/optional-wire $ encode-op-payload (app.schema/Op :user/log-out)
              assert= None $ app.decode/optional-wire $ encode-op-payload (app.schema/Op :paragraph/prepend)
              assert= ([] |reader |password)
                app.decode/optional-wire $ encode-op-payload $ app.schema/Op :user/log-in ([] |reader |password)
              assert=
                {} $ :name :article
                app.decode/optional-wire $ encode-op-payload $ app.schema/Op :router/change
                  {} $ :name :article
              assert=
                {} $ :target |paragraph-1
                app.decode/optional-wire $ encode-op-payload $ app.schema/Op :paragraph/move
                  {} $ :target |paragraph-1
              assert=
                {} $ :id |m-1
                app.decode/optional-wire $ encode-op-payload $ app.schema/Op :session/remove-message |m-1
              assert=
                {} (:id |a-1) (:title "|标题🐈")
                app.decode/optional-wire $ encode-op-payload $ app.schema/Op :article/title (app.schema/ArticleTitle :id |a-1 :title "|标题🐈")
              assert=
                {} (:id |p-1) (:time 42) (:text "|正文🌱")
                app.decode/optional-wire $ encode-op-payload $ app.schema/Op :paragraph/content (app.schema/ParagraphContent :id |p-1 :time 42 :text "|正文🌱")
            :tags $ #{} :operation :unit
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            let
                highlighter $ js-cast hljs 'app.ffi.highlight/HighlightHost
              if config/dev? $ calcit.js/load-console-formatter!
              highlighter .register-language! |clojure clojure-lang
              highlighter .register-language! |bash bash-lang
              highlighter .register-language! |javascript javascript-lang
              render-app!
              connect!
              on-page-touch $ fn ()
                hint-fn $ Fn $ -> Unit
                if (.none? @*store) (connect!)
                , &unit
              println |App-started!
              , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def mount-target
            (query-selector |.app) .unwrap
          :examples $ []
          :schema $ quote respo.dom/DomElement
        'on-server-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-server-data (data)
            match data
              (:map data-map)
                if
                  =
                    get data-map $ EdnValue :tag |kind
                    Some $ EdnValue :tag |patch
                  match
                    get data-map $ EdnValue :tag |data
                    (:some raw-changes)
                      let
                          changes $ schema/read-patch-changes raw-changes
                          prev-twig $ match @*store-twig
                            (:some prev) prev
                            (:none) (edn-diff/TwigVal :nil)
                        when config/dev? $ js/console.log |Changes $ calcit.js/to-js-data changes
                        match (edn-diff/try-patch-twig-val prev-twig changes)
                          (:ok next-twig)
                            match (app.decode/twig-val->wire-map next-twig)
                              (:ok next-store)
                                do
                                  reset! *store-twig $ Some next-twig
                                  reset! *store $ Some next-store
                                  render-app!
                              (:err msg) (js/console.error "|Failed to decode patched store:" msg)
                          (:err err)
                            js/console.error "|Failed to patch store:" $ edn-diff/twig-patch-error-message err
                    (:none) (js/console.warn "|missing patch data:" data)
                  js/console.warn "|unknown server data kind:" data
              _ $ js/console.warn "|unknown server data kind:" data
            , &unit
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            let
                show-hud! $ js-cast hud! $ Fn String String (-> Unit) (:features :js-ffi)
                hide-hud! $ js-cast hud! $ Fn String (JsNullish String) (-> Unit) (:features :js-ffi)
              if
                or
                  .some? $ js-nullish->option client-errors
                  .some? $ js-nullish->option server-errors
                show-hud! |error $ str client-errors &newline server-errors
                do (hide-hud! |inactive nil) (clear-cache!) (render-app!) (println "|Code updated.")
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render! mount-target
              comp-container
                .unwrap-or (get @*states :states) ({})
                , @*store
              , dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'simulate-login! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn simulate-login! ()
            match
              js-ffi.browser/storage-get $ :storage-key config/site
              (:some saved)
                do (println "|Found storage.")
                  match
                    try-parse-cirru-edn-as saved $ List String
                    (:ok credentials)
                      dispatch! $ schema/Op :user/log-in credentials
                    (:err err) (println "|Failed to parse saved credentials:" err)
              (:none) (println "|Found no storage.")
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.client
          :require
            app.decode :refer $ required-field field-is?
            respo.core :refer $ render! clear-cache! realize-ssr!
            respo.cursor :refer $ update-states
            app.comp.container :refer $ comp-container
            cljs.reader :refer $ read-string
            app.schema :as schema
            app.config :as config
            ws-edn.client :refer $ ws-connect! ws-send!
            applied-science.js-interop :as j
            |highlight.js/lib/core :default hljs
            |highlight.js/lib/languages/clojure :default clojure-lang
            |highlight.js/lib/languages/bash :default bash-lang
            |highlight.js/lib/languages/javascript :default javascript-lang
            |url-parse :default url-parse
            cumulo-util.core :refer $ on-page-touch
            |./calcit.build-errors :default client-errors
            |../js-out/calcit.build-errors :default server-errors
            |bottom-tip :default hud!
            js-ffi.browser :refer $ location-snapshot
            app.ffi.highlight :refer $ HighlightHost
            respo.ffi.browser :refer $ query-selector
            js-ffi.contract :as contract
            recollect.edn-diff :as edn-diff
    'app.comp.articles $ %{} 'FileEntry
      :defs $ {}
        'comp-article $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-article (states article focuses)
            let
                article-map article
                article-title $ read-article-title article
                article-id $ decode-map-as (required-field article-map :id) 'String
                focuses-map focuses
                edit-plugin $ use-prompt-with (>> states :edit)
                  {} (:text "|New title?") (:initial article-title)
                  fn (cursor next-state) (app.schema/Op :states cursor next-state)
                remove-plugin $ use-confirm-with (>> states :remove)
                  {} $ :text "|Sure to delete?"
                  fn (cursor next-state) (app.schema/Op :states cursor next-state)
              div
                {}
                  :style $ {} (:margin-right 16) (:margin-bottom 16) (:padding "|8px 16px") (:min-width 320) (:cursor :pointer) (:display :inline-block) (:height 80) (:background-color :white) (:border-radius |6px)
                    :border $ str "|1px solid " $ hsl 0 0 90
                    :box-shadow $ str "|0 0 2px " $ hsl 0 0 0
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op (-> Unit) (:features :io :state)
                      -> Unit
                    d! $ app.schema/Op :session/view-article article-id
                    , &unit
                div
                  {} $ :style ui/row-parted
                  <> article-title $ {} $ :font-size 16
                  div ({})
                    comp-icon :edit
                      {} (:font-size 14)
                        :color $ hsl 200 80 70
                        :cursor :pointer
                      fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op (-> Unit) (:features :io :state)
                          -> Unit
                        .show edit-plugin d! $ fn (result)
                          hint-fn $ Fn String $ -> Unit
                          println "|as result:" result
                          let
                              title $ decode-map-as result String
                            when
                              not $ blank? title
                              d! $ app.schema/Op :article/title $ app.schema/ArticleTitle :id article-id :title title
                          , &unit
                        , &unit
                    space-x 16
                    comp-icon :trash
                      {} (:font-size 14)
                        :color $ hsl 200 80 70
                        :cursor :pointer
                      fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op (-> Unit) (:features :io :state)
                          -> Unit
                        .show remove-plugin d! $ fn ()
                          hint-fn $ Fn $ -> Unit
                          d! $ app.schema/Op :article/remove-one article-id
                          , &unit
                        , &unit
                div
                  {} $ :style $ {}
                    :color $ hsl 0 0 80
                  list->
                    {} $ :style ui/row
                    ->
                      .unwrap-or (get focuses-map article-id)
                        assert-type ([])
                          List $ Map Tag app.schema/WireData
                      .map $ fn (info)
                        let
                            info-map info
                          []
                            decode-map-as (required-field info-map :id) String
                            div
                              {} $ :style $ {} (:margin-right 8)
                              match (read-focus-name info-map)
                                (:some focus-name) (<> focus-name)
                                (:none)
                                  span $ {}
                .render edit-plugin
                .render remove-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue (Map Tag app.schema/WireData)
            Map String $ List $ Map Tag app.schema/WireData
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-articles $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-articles (states router-data)
            let
                router-map router-data
                articles $ decode-map-as
                  field-or router-map :articles $ assert-type ({}) app.schema/WireData
                  Map String $ Map Tag app.schema/WireData
                focuses $ decode-map-as
                  field-or router-map :focuses $ assert-type ({}) app.schema/WireData
                  Map String $ List $ Map Tag app.schema/WireData
                create-plugin $ use-prompt-with (>> states :create)
                  {} (:text "|Title of article:") (:initial |)
                  fn (cursor next-state) (app.schema/Op :states cursor next-state)
              div
                {} $ :style $ merge ui/flex
                  {} $ :padding 16
                div
                  {} $ :style $ {} (:font-size 24) (:font-weight 300) (:font-family ui/font-fancy)
                    :color $ hsl 0 0 70
                  <> |Articles
                list->
                  {} $ :style $ merge ui/row
                    {} $ :flex-wrap :wrap
                  -> articles keys .to-list (sort &compare)
                    map $ fn (key)
                      let
                          article $ .unwrap $ get articles key
                        [] key $ comp-article
                          >> states $ decode-map-as (required-field article :id) 'String
                          , article focuses
                div ({})
                  button
                    {}
                      :style $ merge style/button $ {} (:padding "|4px 16px")
                      :on-click $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op (-> Unit) (:features :io :state)
                          -> Unit
                        .show create-plugin d! $ fn (result)
                          hint-fn $ Fn String $ -> Unit
                          let
                              title $ decode-map-as result String
                            when
                              not $ blank? title
                              d! $ app.schema/Op :article/create title
                          , &unit
                        , &unit
                    <> "|Create Article"
                .render create-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue (Map Tag app.schema/WireData) (-> respo.schema/Component) (:features :io :js-ffi :state)
        'read-article-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-article-title (value)
            let
                value-map $ decode-map-as value $ Map Tag app.schema/WireData
              decode-map-as (required-field value-map :title) 'String
          :examples $ []
          :schema $ quote $ Fn T (-> String) (:generics T)
          :tests $ []
            %{} 'TestEntry (:name |empty-and-unicode-text)
              :code $ quote $ do
                assert= | $ read-article-title $ {} (:title |)
                assert= "|内容🌱" $ read-article-title $ {} (:title "|内容🌱") (:extra false)
              :tags $ #{} :text-boundary :unit
            %{} 'TestEntry (:name |rejects-missing-and-non-text)
              :code $ quote $ do
                assert= true $ try
                  do
                    read-article-title $ {}
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
                assert= true $ try
                  do
                    read-article-title $ {} $ :title 4
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
              :tags $ #{} :text-boundary :unit
        'read-focus-name $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-focus-name (info)
            let
                info-map $ decode-map-as info $ Map Tag app.schema/WireData
              match (app.decode/optional-wire-field info-map :name)
                (:some raw-name)
                  Some $ decode-map-as raw-name 'String
                (:none) None
          :examples $ []
          :schema $ quote $ Fn T
            -> $ Option String
            :generics T
          :tests $ [] $ %{} 'TestEntry (:name |missing-name-remains-absent)
            :code $ quote $ do
              assert= None $ read-focus-name $ {}
              assert= None $ read-focus-name $ {} (:name None)
              assert= (Some |)
                read-focus-name $ {} $ :name |
            :tags $ #{} :text-boundary :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.articles
          :require
            app.decode :refer $ required-field optional-field field-or
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> >> list-> span div button textarea
            respo.comp.space :refer $ space-x
            app.style :as style
            feather.core :refer $ comp-icon comp-i
            respo-alerts.core :refer $ use-confirm-with use-prompt-with
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'NavigationView $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct NavigationView (:logged-in? Bool)
            :count $ Option Number
          :examples $ []
          :schema $ quote StructDef
        'StoreView $ %{} 'CodeEntry
          :doc "|Typed view of the untyped store map synced from the server, decoded once per render by read-store-view."
          :code $ quote $ defstruct StoreView (:navigation app.comp.container/NavigationView)
            :router $ Map Tag app.schema/WireData
            :route-name $ Option Tag
            :route-data app.schema/WireData
            :paragraph-id $ Option String
            :color $ Option String
            :messages $ Map String app.schema/WireData
          :examples $ []
          :schema $ quote StructDef
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (states store)
            match store
              (:none)
                assert-type (comp-offline) respo.schema/ChildNode
              (:some store-map)
                let
                    view $ read-store-view store-map
                    navigation-view $ :navigation view
                    logged-in? $ :logged-in? navigation-view
                    router $ :router view
                    route-name $ :route-name view
                    route-data $ :route-data view
                    paragraph-id $ :paragraph-id view
                    article? $ option-is? route-name :article
                    article-data $ if article?
                      decode-map-as route-data $ Map Tag app.schema/WireData
                      assert-type ({}) (Map Tag app.schema/WireData)
                    editing-id $ if (and logged-in? article?) paragraph-id None
                  assert-type
                    div
                      {} $ :style $ merge ui/global ui/fullscreen ui/column
                      div
                        {} $ :style $ merge ui/expand ui/row
                        comp-navigation logged-in? $ :count navigation-view
                        if logged-in?
                          match route-name
                            (:some name)
                              match name
                                :profile $ assert-type
                                  comp-profile (required-field store-map :user) (app.decode/read-member-names route-data)
                                  , respo.schema/ChildNode
                                :home $ assert-type
                                  comp-articles (>> states :articles)
                                    decode-map-as route-data $ Map Tag app.schema/WireData
                                  , respo.schema/ChildNode
                                :article $ assert-type
                                  div
                                    {} $ :style $ merge ui/row ui/flex
                                    comp-previewer (>> states :previewer) (required-field article-data :article) (required-field article-data :focuses)
                                      app.decode/read-member-names $ required-field article-data :members
                                      , paragraph-id
                                  , respo.schema/ChildNode
                                _ $ render-unknown-route router
                            (:none) (render-unknown-route router)
                          assert-type
                            comp-login $ >> states :login
                            , respo.schema/ChildNode
                      comp-editor-panel (>> states :editor) editing-id $ match editing-id
                        (:some editing-key)
                          match (get article-data :article)
                            (:some raw-article)
                              let
                                  art-map $ decode-map-as raw-article $ Map Tag app.schema/WireData
                                match (get art-map :paragraphs)
                                  (:some raw-paras)
                                    let
                                        paras-map $ decode-map-as raw-paras $ Map String (Map Tag app.schema/WireData)
                                      .unwrap-or (get paras-map editing-key)
                                        assert-type ({}) (Map Tag app.schema/WireData)
                                  (:none)
                                    assert-type ({}) (Map Tag app.schema/WireData)
                            (:none)
                              assert-type ({}) (Map Tag app.schema/WireData)
                        (:none)
                          assert-type ({}) (Map Tag app.schema/WireData)
                      comp-messages (:messages view) ({})
                        fn (info d!)
                          d! $ app.schema/Op :session/remove-message $ app.decode/read-message-id info
                      comp-status-color $ :color view
                      if dev?
                        Some $ comp-inspect |Store store-map $ {} (:bottom 0) (:right 0) (:max-width |100%)
                        , None
                      if dev?
                        Some $ comp-reel (read-reel-length store-map)
                          {} (:right 0) (:bottom 40)
                        , None
                    , respo.schema/ChildNode
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue
            Option $ Map Tag app.schema/WireData
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-offline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-offline ()
            div
              {} $ :style $ merge ui/global ui/fullscreen ui/center
              span
                {}
                  :style $ {} $ :cursor :pointer
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op (-> Unit) (:features :io :state)
                      -> Unit
                    d! $ app.schema/Op :effect/connect
                <> "|Socket broken! Click to retry." $ {} (:font-family ui/font-fancy) (:font-weight 100) (:font-size 32)
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component) (:features :io :state)
        'comp-status-color $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-status-color (color)
            let
                indicator-style $ {} (:position :absolute) (:top 8) (:right 8) (:border-radius |8px) (:height 16) (:width 16) (:transition-duration |200ms) (:opacity 0.8) (:pointer-events :none)
              div $ {} $ :style
                match color
                  (:some color-value) (assoc indicator-style :background-color color-value)
                  (:none) indicator-style
          :examples $ []
          :schema $ quote $ Fn (Option String) (-> respo.schema/Component)
        'read-navigation-view $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-navigation-view (store)
            let
                store-map $ decode-map-as store $ Map Tag app.schema/WireData
              NavigationView :logged-in?
                decode-map-as (required-field store-map :logged-in?) 'Bool
                , :count $ match (app.decode/optional-wire-field store-map :count)
                  (:some raw-count)
                    Some $ decode-map-as raw-count 'Number
                  (:none) None
          :examples $ []
          :schema $ quote $ Fn StoreInput (-> NavigationView) (:generics StoreInput)
          :tests $ []
            %{} 'TestEntry (:name |guest-count-is-absent-not-zero)
              :code $ quote $ let
                  view $ read-navigation-view $ {} (:logged-in? false)
                assert= false $ :logged-in? view
                assert= None $ :count view
              :tags $ #{} :navigation-view :unit
            %{} 'TestEntry (:name |present-zero-count)
              :code $ quote $ let
                  view $ read-navigation-view $ {} (:logged-in? true) (:count 0)
                assert= true $ :logged-in? view
                assert= (Some 0) (:count view)
              :tags $ #{} :navigation-view :unit
            %{} 'TestEntry (:name |navigation-view-keeps-source-extra-fields)
              :code $ quote $ let
                  store $ {} (:logged-in? false) (:count 2) (:payload |preserved)
                  view $ read-navigation-view store
                assert= false $ :logged-in? view
                assert= (Some 2) (:count view)
                assert= (Some |preserved) (get store :payload)
              :tags $ #{} :navigation-view :unit
            %{} 'TestEntry (:name |rejects-untyped-navigation-values)
              :code $ quote $ do
                assert= true $ try
                  do
                    read-navigation-view $ {} $ :logged-in? |not-a-bool
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
                assert= true $ try
                  do
                    read-navigation-view $ {} (:logged-in? false) (:count |not-a-number)
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
                assert= true $ try
                  do
                    read-navigation-view $ {}
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
              :tags $ #{} :navigation-view :unit
            %{} 'TestEntry (:name |explicit-nil-count-is-absent)
              :code $ quote $ let
                  view $ read-navigation-view $ {} (:logged-in? false) (:count None)
                assert= None $ :count view
              :tags $ #{} :navigation-view :unit
        'read-reel-length $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-reel-length (store)
            let
                store-map $ decode-map-as store $ Map Tag app.schema/WireData
              decode-map-as (required-field store-map :reel-length) 'Number
          :examples $ []
          :schema $ quote $ Fn StoreInput (-> Number) (:generics StoreInput)
          :tests $ []
            %{} 'TestEntry (:name |preserves-zero-and-numeric-record-count)
              :code $ quote $ do
                assert= 0 $ read-reel-length $ {} (:reel-length 0)
                assert= 2 $ read-reel-length $ {} (:reel-length 2)
              :tags $ #{} :projection :unit
            %{} 'TestEntry (:name |rejects-missing-or-text-count)
              :code $ quote $ do
                assert= true $ try
                  do
                    read-reel-length $ {}
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
                assert= true $ try
                  do
                    read-reel-length $ {} $ :reel-length |2
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
              :tags $ #{} :projection :unit
        'read-store-view $ %{} 'CodeEntry
          :doc "|Decode the store map into StoreView. Guests get an empty router; a router without :data gets an empty map."
          :code $ quote $ defn read-store-view (store)
            let
                store-map $ decode-map-as store $ Map Tag app.schema/WireData
                navigation $ read-navigation-view store-map
                session $ decode-map-as (required-field store-map :session) (Map Tag app.schema/WireData)
                router $ if (:logged-in? navigation)
                  decode-map-as (required-field store-map :router) (Map Tag app.schema/WireData)
                  {}
                route-name $ match (app.decode/optional-wire-field router :name)
                  (:some raw-name)
                    Some $ decode-map-as raw-name 'Tag
                  (:none) None
                paragraph-id $ match (app.decode/optional-wire-field session :paragraph-id)
                  (:some raw-id)
                    Some $ decode-map-as raw-id 'String
                  (:none) None
                color $ match (app.decode/optional-wire-field store-map :color)
                  (:some raw-color)
                    Some $ decode-map-as raw-color 'String
                  (:none) None
                messages $ decode-map-as
                  .unwrap-or (get session :messages) ({})
                  Map String app.schema/WireData
              StoreView :navigation navigation :router router :route-name route-name :route-data
                field-or router :data $ assert-type ({}) app.schema/WireData
                , :paragraph-id paragraph-id :color color :messages messages
          :examples $ []
          :schema $ quote $ Fn StoreInput (-> StoreView) (:generics StoreInput)
          :tests $ []
            %{} 'TestEntry (:name |guest-store-has-empty-router)
              :code $ quote $ let
                  view $ read-store-view $ {} (:logged-in? false) (:reel-length 0)
                    :session $ {} $ :paragraph-id None
                assert= false $ :logged-in? $ :navigation view
                assert= ({}) (:router view)
                assert= None $ :route-name view
                assert= ({}) (:route-data view)
                assert= None $ :paragraph-id view
                assert= None $ :color view
                assert= ({}) (:messages view)
              :tags $ #{} :navigation-view :unit
            %{} 'TestEntry (:name |logged-in-store-decodes-route-and-editing-state)
              :code $ quote $ let
                  view $ read-store-view $ {} (:logged-in? true) (:count 2) (:color |#abc)
                    :session $ {} (:paragraph-id |T)
                      :messages $ {} $ |m
                        {} $ :text |hi
                    :router $ {} (:name :article)
                      :data $ {} $ :paragraph-id |T
                assert= (Some 2)
                  :count $ :navigation view
                assert= (Some :article) (:route-name view)
                assert=
                  {} $ :paragraph-id |T
                  :route-data view
                assert= (Some |T) (:paragraph-id view)
                assert= (Some |#abc) (:color view)
                assert= 1 $ count $ :messages view
              :tags $ #{} :navigation-view :unit
            %{} 'TestEntry (:name |rejects-missing-session-and-logged-in-router)
              :code $ quote $ do
                assert= true $ try
                  do
                    read-store-view $ {} $ :logged-in? false
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
                assert= true $ try
                  do
                    read-store-view $ {} (:logged-in? true)
                      :session $ {}
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
              :tags $ #{} :navigation-view :unit
        'render-unknown-route $ %{} 'CodeEntry (:doc "|Fallback for a router without a known :name.")
          :code $ quote $ defn render-unknown-route (router)
            div
              {} $ :style ui/flex
              <> $ str router
          :examples $ []
          :schema $ quote $ Fn (Map Tag V) (-> respo.schema/ChildNode) (:generics V)
        'style-body $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-body
            {} $ :padding "|8px 16px"
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            app.decode :refer $ required-field optional-field field-or option-is?
            hsl.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> div span >> button
            respo.comp.inspect :refer $ comp-inspect
            app.comp.navigation :refer $ comp-navigation
            app.comp.profile :refer $ comp-profile
            app.comp.login :refer $ comp-login
            respo-message.comp.messages :refer $ comp-messages
            cumulo-reel.comp.reel :refer $ comp-reel
            app.config :refer $ dev?
            app.comp.previewer :refer $ comp-previewer
            app.comp.editor-panel :refer $ comp-editor-panel
            app.comp.articles :refer $ comp-articles
    'app.comp.editor-panel $ %{} 'FileEntry
      :defs $ {}
        'EditorInputProps $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct EditorInputProps
            :style $ Map Tag respo-ui.schema/StyleValue
            :class-name String
            :placeholder String
            :value String
            :on-input respo.schema/EventHandler
            :on-keydown respo.schema/EventHandler
          :examples $ []
          :schema $ quote StructDef
        'comp-editor-panel $ %{} 'CodeEntry
          :doc "|Editor for the paragraph being edited. editing-id is absent when nothing is edited; the panel then collapses and renders no handlers, so the empty sort-id fallback is never dispatched."
          :code $ quote $ defcomp comp-editor-panel (states editing-id paragraph)
            let
                states-map $ decode-map-as states $ Map Tag app.schema/WireData
                paragraph-map $ decode-map-as paragraph $ Map Tag app.schema/WireData
                cursor $ required-field states-map :cursor
                state $ decode-map-as
                  field-or states-map :data $ assert-type
                    {} (:text |) (:time 0)
                    , app.schema/WireData
                  Map Tag app.schema/WireData
                visible? $ .some? editing-id
                sort-id $ .unwrap-or editing-id |
                remove-plugin $ use-confirm-with (>> states :remove)
                  {}
                    :style $ {} (:cursor :pointer) (:position :absolute) (:right 8) (:color :red)
                    :text "|Sure to delete?"
                  fn (cursor next-state) (app.schema/Op :states cursor next-state)
              div
                {} $ :style $ merge ui/column
                  {} (:transition-duration |200ms) (:transition-timing-function :linear) (:position :relative) (:transition-property :height)
                    :height $ if visible? |40% |0%
                    :background-color $ hsl 0 0 100
                    :border-top $ str "|1px solid " $ hsl 0 0 90
                    :padding $ if visible? 8 0
                    :padding-left $ if visible? 88 0
                match editing-id
                  (:some _editing)
                    Some $ div
                      {} $ :style $ merge ui/flex ui/column
                        {} (:max-width 960) (:width |100%) (:margin :auto)
                      comp-editor-toolbar states sort-id
                      space-y 8
                      textarea $ EditorInputProps :style style-editor-input :class-name |editor-area :placeholder |Paragraph :value (read-editor-text state paragraph-map) :on-input
                        fn (e d!)
                          hint-fn $ Fn respo.schema/RespoEvent
                            Fn *dispatch-op (-> Unit) (:features :io :state)
                            -> Unit
                          let
                              timestamp $ decode-map-as (js/Date.now) 'Number
                              value $ decode-map-as (:value e) 'String
                              state-cursor $ decode-map-as cursor $ List respo.schema/CoordKey
                            d! $ app.schema/Op :states state-cursor $ {} (:time timestamp) (:text value)
                            d! $ app.schema/Op :paragraph/content $ app.schema/ParagraphContent :id sort-id :time timestamp :text value
                            , &unit
                        , :on-keydown $ fn (e d!)
                          hint-fn $ Fn respo.schema/RespoEvent
                            Fn *dispatch-op (-> Unit) (:features :io :state)
                            -> Unit
                          when
                            match
                              js-nullish->option $ :keycode e
                              (:some code) (= code 27)
                              (:none) false
                            d! $ app.schema/Op :paragraph/finish-editing sort-id
                          , &unit
                  (:none) None
                match editing-id
                  (:some _editing)
                    Some $ comp-icon :trash
                      {} (:font-size 14) (:cursor :pointer)
                        :color $ hsl 200 80 70
                      fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op (-> Unit) (:features :io :state)
                          -> Unit
                        .show remove-plugin d! $ fn ()
                          hint-fn $ Fn $ -> Unit
                          d! $ app.schema/Op :paragraph/remove sort-id
                          , &unit
                        , &unit
                  (:none) None
                .render remove-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue (Option String) (Map Tag app.schema/WireData) (-> respo.schema/Component) (:features :io :js-ffi :state)
        'read-editor-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-editor-text (state paragraph)
            let
                state-map $ decode-map-as state $ Map Tag app.schema/WireData
                paragraph-map $ decode-map-as paragraph $ Map Tag app.schema/WireData
                state-time $ decode-map-as (required-field state-map :time) 'Number
                paragraph-time $ decode-map-as (required-field paragraph-map :time) 'Number
              if (> state-time paragraph-time)
                decode-map-as (required-field state-map :text) 'String
                decode-map-as (required-field paragraph-map :content) 'String
          :examples $ []
          :schema $ quote $ Fn S P (-> String) (:generics S P)
          :tests $ []
            %{} 'TestEntry (:name |strictly-newer-local-edit-wins)
              :code $ quote $ do
                assert= "|local🌱" $ read-editor-text
                  {} (:time 20) (:text "|local🌱")
                  {} (:time 10) (:content |remote)
                assert= |remote $ read-editor-text
                  {} (:time 10) (:text |local)
                  {} (:time 10) (:content |remote)
                assert= | $ read-editor-text
                  {} (:time 0) (:text |local)
                  {} (:time 1) (:content |)
              :tags $ #{} :editor-text :unit
            %{} 'TestEntry (:name |rejects-invalid-time-without-defaulting)
              :code $ quote $ assert= true
                try
                  do
                    read-editor-text
                      {} (:time |bad) (:text |local)
                      {} (:time 10) (:content |remote)
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
              :tags $ #{} :editor-text :unit
        'style-editor-input $ %{} 'CodeEntry (:doc |)
          :code $ quote $ merge ui/textarea ui/flex
            decode-map-as
              {} (:width |100%) (:min-height |20vh) (:resize :vertical) (:padding 16) (:font-family ui/font-code) (:font-size 13) (:border-radius |4px) (:line-height |1.6em) (:padding-bottom 120)
                :border $ str "|1px solid " $ hsl 240 80 90
                :background-color $ hsl 0 0 100
              Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.editor-panel
          :require
            app.decode :refer $ required-field field-or field-is?
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> >> list-> span div button textarea
            respo-md.comp.md :refer $ comp-md-block
            respo.comp.space :refer $ space-y
            app.style :as style
            app.comp.editor-toolbar :refer $ comp-editor-toolbar
            feather.core :refer $ comp-i comp-icon
            respo-alerts.core :refer $ use-confirm-with
    'app.comp.editor-toolbar $ %{} 'FileEntry
      :defs $ {}
        'ToolbarCloseProps $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ToolbarCloseProps
            :style $ Map Tag respo-ui.schema/StyleValue
            :on-click respo.schema/EventHandler
          :examples $ []
          :schema $ quote StructDef
        'ToolbarDragProps $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ToolbarDragProps
            :style $ Map Tag respo-ui.schema/StyleValue
            :draggable Bool
            :on-dragstart respo.schema/EventHandler
          :examples $ []
          :schema $ quote StructDef
        'comp-editor-toolbar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-editor-toolbar (states sort-id)
            div
              ToolbarDragProps :style style-editor-toolbar :draggable true :on-dragstart $ fn (e d!)
                hint-fn $ Fn respo.schema/RespoEvent
                  Fn *dispatch-op (-> Unit) (:features :io :state)
                  -> Unit
                let
                    event $ js-ffi.browser/drag-event-host $ :event e
                    data-transfer $ js-ffi.browser/data-transfer-host $ .unwrap
                      js-nullish->option $ calcit.js/js-get event :data-transfer
                  .set-data! data-transfer |text $ str sort-id
                , &unit
              span
                ToolbarCloseProps :style
                  {} $ :cursor :pointer
                  , :on-click $ on-close states sort-id
                comp-i :chevron-down 14 $ hsl 200 80 70
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue String (-> respo.schema/Component) (:features :io :js-ffi :state)
        'dispatch-editor-close! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch-editor-close! (cursor paragraph-key dispatch!)
            dispatch! $ app.schema/Op :paragraph/finish-editing paragraph-key
            dispatch! $ app.schema/Op :states cursor None
            , &unit
          :examples $ []
          :schema $ quote $ Fn (List respo.schema/CoordKey) String
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :features :io :state
        'on-close $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-close (states sort-id)
            let
                states-map $ decode-map-as states $ Map Tag app.schema/WireData
                cursor $ decode-map-as
                  .unwrap $ get states-map :cursor
                  List respo.schema/CoordKey
                paragraph-key sort-id
              fn (event dispatch!)
                hint-fn $ Fn respo.schema/RespoEvent
                  Fn *dispatch-op (-> Unit) (:features :io :state)
                  -> Unit
                dispatch-editor-close! cursor paragraph-key dispatch!
          :examples $ []
          :schema $ quote $ Fn S String
            -> $ Fn respo.schema/RespoEvent
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            :generics S
            :features :io :state
          :tests $ []
            %{} 'TestEntry (:name |dispatches-finish-before-clear-on-mixed-cursor)
              :code $ quote $ let
                  cursor $ [] :editor |paragraph 2
                  calls $ ref 0
                assert= &unit $ dispatch-editor-close! cursor |c32 $ fn (op)
                  hint-fn $ Fn *dispatch-op $ -> Unit
                  assert=
                    if
                      = (deref calls) 0
                      app.schema/Op :paragraph/finish-editing |c32
                      app.schema/Op :states cursor None
                    , op
                  reset! calls $ inc $ deref calls
                  , &unit
                assert= 2 $ deref calls
              :tags $ #{} :toolbar-close :unit
            %{} 'TestEntry (:name |rejects-invalid-cursor-before-creating-handler)
              :code $ quote $ assert= true
                try
                  do
                    on-close
                      {} $ :cursor |not-a-list
                      , |c32
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
              :tags $ #{} :toolbar-close :unit
        'style-editor-toolbar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ merge ui/row
            decode-map-as
              {} (:font-size 16) (:justify-content :flex-end) (:cursor :move) (:padding "|0 8px")
              Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.editor-toolbar
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> >> list-> span div button textarea
            respo-md.comp.md :refer $ comp-md-block
            app.style :as style
            feather.core :refer $ comp-i
            js-ffi.browser :as browser
    'app.comp.login $ %{} 'FileEntry
      :defs $ {}
        'LoginFields $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct LoginFields (:username String) (:password String)
          :examples $ []
          :schema $ quote StructDef
        'comp-login $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-login (states)
            let
                states-map $ decode-map-as states $ Map Tag app.schema/WireData
                cursor $ decode-map-as (required-field states-map :cursor) (List respo.schema/CoordKey)
                state $ decode-map-as
                  field-or states-map :data $ assert-type initial-state schema/WireData
                  Map Tag app.schema/WireData
                fields $ read-login-fields state
              div
                {} $ :style $ merge ui/flex ui/center
                div
                  {} $ :style $ merge ui/center
                    {} $ :max-width 200
                  div
                    {} $ :style $ {}
                    div ({})
                      comp-md-block "|Tabletwo is a realtime Markdown editing tool. Pick a name to join:" $ {} $ :style
                        {} (:line-height |1.4em) (:text-align :center)
                    space-y 16
                    div ({})
                      input $ {} (:placeholder |Username)
                        :value $ :username fields
                        :style $ merge ui/input $ {} (:width 200)
                        :on-input $ on-input cursor state :username
                    ; div ({})
                      input $ {} (:placeholder |Password)
                        :value $ :password fields
                        :style ui/input
                        :on-input $ on-input cursor state :password
                  space-y 8
                  div
                    {} $ :style $ {} (:text-align :right)
                    span $ {} (:inner-text "|Sign up")
                      :style $ merge style/link
                      :on-click $ on-submit (:username fields) (:password fields) true
                    space-x 8
                    span $ {} (:inner-text "|Log in")
                      :style $ merge style/link
                      :on-click $ on-submit (:username fields) (:password fields) false
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue (-> respo.schema/Component) (:features :io :js-ffi :state)
        'dispatch-input! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch-input! (cursor state field value dispatch!)
            dispatch! $ schema/Op :states cursor $ assoc state field (decode-map-as value String)
            , &unit
          :examples $ []
          :schema $ quote $ Fn (List respo.schema/CoordKey) (Map Tag schema/WireData) Tag V
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :generics V
            :features :io :state
        'initial-state $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def initial-state
            {} (:username |) (:password |)
          :examples $ []
          :schema $ quote $ Map Tag String
        'on-input $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-input (cursor state field)
            fn (event dispatch!)
              hint-fn $ Fn respo.schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
              dispatch-input! cursor state field (:value event) dispatch!
          :examples $ []
          :schema $ quote $ Fn (List respo.schema/CoordKey) (Map Tag schema/WireData) Tag
            -> $ Fn respo.schema/RespoEvent
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            :features :io :state
          :tests $ []
            %{} 'TestEntry (:name |dispatches-one-state-enum-with-mixed-cursor)
              :code $ quote $ let
                  cursor $ [] :login |panel 2
                  state $ {} (:username |old) (:password |secret) (:extra false)
                  calls $ ref 0
                assert= &unit $ dispatch-input! cursor state :username "|用户🌱" $ fn (op)
                  hint-fn $ Fn *dispatch-op $ -> Unit
                  assert=
                    :: :states cursor $ assoc state :username "|用户🌱"
                    , op
                  reset! calls $ inc $ deref calls
                  , &unit
                assert= 1 $ deref calls
                assert= |old $ .unwrap $ get state :username
              :tags $ #{} :login-fields :unit
            %{} 'TestEntry (:name |rejects-non-text-before-dispatch)
              :code $ quote $ let
                  calls $ ref 0
                assert= true $ try
                  do
                    dispatch-input! ([]) initial-state :password 9 $ fn (op)
                      hint-fn $ Fn *dispatch-op $ -> Unit
                      reset! calls $ inc $ deref calls
                      , &unit
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
                assert= 0 $ deref calls
              :tags $ #{} :login-fields :unit
        'on-submit $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-submit (username password signup?)
            fn (e dispatch!)
              hint-fn $ Fn respo.schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
              if signup?
                dispatch! $ schema/Op :user/sign-up $ [] username password
                dispatch! $ schema/Op :user/log-in $ [] username password
              storage-set! (:storage-key config/site)
                format-cirru-edn $ [] username password
              , &unit
          :examples $ []
          :schema $ quote $ Fn String String Bool
            -> $ Fn respo.schema/RespoEvent
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            :features :io :js-ffi :state
        'read-login-fields $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-login-fields (state)
            let
                state-map $ decode-map-as state $ Map Tag app.schema/WireData
              LoginFields :username
                decode-map-as (required-field state-map :username) 'String
                , :password $ decode-map-as (required-field state-map :password) 'String
          :examples $ []
          :schema $ quote $ Fn T (-> LoginFields) (:generics T)
          :tests $ []
            %{} 'TestEntry (:name |empty-and-unicode-fields-preserve-extras)
              :code $ quote $ let
                  empty-fields $ read-login-fields initial-state
                  source $ {} (:username "|用户🌱") (:password "|密钥") (:extra false)
                  filled $ read-login-fields source
                assert= | $ :username empty-fields
                assert= | $ :password empty-fields
                assert= "|用户🌱" $ :username filled
                assert= "|密钥" $ :password filled
                assert= (Some false) (get source :extra)
              :tags $ #{} :login-fields :unit
            %{} 'TestEntry (:name |rejects-invalid-and-missing-fields)
              :code $ quote $ do
                assert= true $ try
                  do
                    read-login-fields $ {} (:username 2) (:password |)
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
                assert= true $ try
                  do
                    read-login-fields $ {} $ :username |
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
              :tags $ #{} :login-fields :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.login
          :require
            app.decode :refer $ required-field field-or
            respo.core :refer $ defcomp <> div input button span
            respo.comp.space :refer $ space-x space-y
            respo.comp.inspect :refer $ comp-inspect
            respo-ui.core :as ui
            app.schema :as schema
            app.style :as style
            respo-md.comp.md :refer $ comp-md-block
            app.config :as config
            js-ffi.browser :refer $ storage-set!
    'app.comp.navigation $ %{} 'FileEntry
      :defs $ {}
        'NavigationProps $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct NavigationProps
            :style $ Map Tag respo-ui.schema/StyleValue
            :on-click respo.schema/EventHandler
          :examples $ []
          :schema $ quote StructDef
        'comp-navigation $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-navigation (logged-in? members-count)
            div
              {} $ :style $ merge ui/column-parted
                {} (:justify-content :space-between) (:padding |16px) (:font-size 16) (:font-family ui/font-fancy) (:width 80)
                  :background-color $ hsl 0 0 98
                  :border-right "|1px solid #eaeaea"
              div
                {} $ :style ui/column
                div
                  NavigationProps :on-click
                    fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op (-> Unit) (:features :io :state)
                        -> Unit
                      d! $ app.schema/Op :router/change $ {} (:name :home)
                      , &unit
                    , :style style-entry
                  <> |Table $ {} $ :font-size 14
                  <> (navigation-count-text members-count)
                    {} $ :font-size 20
              div
                NavigationProps :style
                  {} $ :cursor |pointer
                  , :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op (-> Unit) (:features :io :state)
                      -> Unit
                    d! $ app.schema/Op :router/change $ {} (:name :profile)
                    , &unit
                <> $ if logged-in? |Me |Guest
          :examples $ []
          :schema $ quote $ Fn Bool (Option Number) (-> respo.schema/Component) (:features :io :state)
        'navigation-count-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn navigation-count-text (members-count)
            match members-count
              (:some value) (str value)
              (:none) |
          :examples $ []
          :schema $ quote $ Fn (Option Number) (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |missing-and-zero-count-display)
            :code $ quote $ do
              assert= | $ navigation-count-text None
              assert= |0 $ navigation-count-text $ Some 0
              assert= |2 $ navigation-count-text $ Some 2
            :tags $ #{} :navigation-view :unit
        'style-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-entry
            decode-map-as
              {} (:cursor :pointer) (:padding "|8px 0")
              Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.navigation
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> span div
    'app.comp.previewer $ %{} 'FileEntry
      :defs $ {}
        'ParagraphDropProps $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ParagraphDropProps
            :style $ Map Tag respo-ui.schema/StyleValue
            :on-drop respo.schema/EventHandler
            :on-dragover respo.schema/EventHandler
            :on-dragenter respo.schema/EventHandler
          :examples $ []
          :schema $ quote StructDef
        'article-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn article-text (article)
            let
                title $ read-article-title article
                paragraphs $ decode-map-as (required-field article :paragraphs)
                  Map String $ Map Tag app.schema/WireData
                entries $ map-entries paragraphs
                contents $ -> entries
                  .sort-by $ fn (entry)
                    hint-fn $ Fn
                      MapEntry String $ Map Tag app.schema/WireData
                      -> String
                    :key entry
                  .map $ fn (entry)
                    hint-fn $ Fn
                      MapEntry String $ Map Tag app.schema/WireData
                      -> String
                    read-paragraph-content $ :value entry
              str &newline "|# " title &newline &newline |---- &newline &newline $ .join-string contents $ str &newline &newline |---- &newline &newline
          :examples $ []
          :schema $ quote $ Fn (Map Tag V) (-> String) (:generics V)
          :tests $ []
            %{} 'TestEntry (:name |export-orders-keys-and-preserves-unicode)
              :code $ quote $ let
                  article $ {} (:title "|协作🐈")
                    :paragraphs $ {}
                      |b $ {} $ :content "|第二段"
                      |a $ {} $ :content |<first>
                  expected $ str &newline "|# 协作🐈" &newline &newline |---- &newline &newline |<first> &newline &newline |---- &newline &newline "|第二段"
                assert= expected $ article-text article
              :tags $ #{} :export :unit
            %{} 'TestEntry (:name |export-empty-paragraphs-preserves-header)
              :code $ quote $ let
                  article $ {} (:title |)
                    :paragraphs $ {}
                assert= (str &newline "|# " &newline &newline |---- &newline &newline) (article-text article)
              :tags $ #{} :export :unit
            %{} 'TestEntry (:name |export-rejects-invalid-wire-fields)
              :code $ quote $ let
                  rejected? $ fn (article)
                    hint-fn $ Fn (Map Tag Dynamic) (-> Bool)
                    try
                      do (article-text article) false
                      fn (message)
                        hint-fn $ Fn String $ -> Bool
                        , true
                assert= true $ rejected? $ {} (:title 42)
                  :paragraphs $ {}
                assert= true $ rejected? $ {} (:title |Title)
                  :paragraphs $ {} $ 1
                    {} $ :content |body
                assert= true $ rejected? $ {} (:title |Title)
                  :paragraphs $ {} $ |a
                    {} $ :content 42
              :tags $ #{} :export :unit
        'comp-info-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-info-list (focus-list)
            let
                focus-records $ read-focus-list focus-list
              list->
                {} $ :style ui/row
                -> focus-records $ .map $ fn (info)
                  let
                      info-map info
                    []
                      decode-map-as (required-field info-map :sid) Number
                      div
                        {} $ :style $ {} (:padding "|0 8px") (:border-radius |16px) (:margin-right 8)
                          :border $ str "|1px solid " $ hsl 0 0 90
                        match (read-focus-name info-map)
                          (:none)
                            span $ {}
                          (:some focus-name) (<> focus-name)
          :examples $ []
          :schema $ quote $ Fn
            List $ Map Tag app.schema/WireData
            -> respo.schema/Component
            :features :js-ffi
        'comp-paragraph $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-paragraph (states sort-id paragraph focus-list focused?)
            let
                paragraph-map paragraph
                paragraph-text $ read-paragraph-content paragraph
              div
                ParagraphDropProps :style style-paragraph-drop :on-drop
                  fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op (-> Unit) (:features :io :state)
                      -> Unit
                    let
                        event $ js-ffi.browser/drag-event-host $ :event e
                        data-transfer $ js-ffi.browser/data-transfer-host $ .unwrap
                          js-nullish->option $ calcit.js/js-get event :data-transfer
                        data $ data-transfer .get-data |text
                      event .stop-propagation!
                      if (not= sort-id data)
                        d! $ app.schema/Op :paragraph/move $ {} (:target data)
                          :base $ decode-map-as sort-id String
                    , &unit
                  , :on-dragover
                    fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op (-> Unit) (:features :io :state)
                        -> Unit
                      let
                          event $ js-ffi.browser/drag-event-host $ :event e
                        event .prevent-default!
                      , &unit
                    , :on-dragenter $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op (-> Unit) (:features :io :state)
                        -> Unit
                      let
                          event $ js-ffi.browser/drag-event-host $ :event e
                        event .prevent-default!
                      , &unit
                comp-md-block paragraph-text $ {} (:class-name |preview-content)
                  :style $ {} $ :padding "|0 16px"
                  :highlight $ fn (code lang)
                    hint-fn $ Fn String String $ -> String
                    if (contains? supprted-langs lang)
                      let
                          highlighter $ js-cast hljs 'app.ffi.highlight/HighlightHost
                          result $ highlighter .highlight
                            .unwrap-or (get supprted-langs lang) |
                            , code
                        result :value
                      let
                          esc $ js-cast escape-html $ Fn String (-> String) (:features :js-ffi)
                        esc code
                div
                  ToolbarDragProps :style style-paragraph-toolbar :draggable true :on-dragstart $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op (-> Unit) (:features :io :state)
                      -> Unit
                    let
                        event $ js-ffi.browser/drag-event-host $ :event e
                        data-transfer $ js-ffi.browser/data-transfer-host $ .unwrap
                          js-nullish->option $ calcit.js/js-get event :data-transfer
                      data-transfer .set-data! |text $ str sort-id
                    , &unit
                  comp-info-list focus-list
                  div
                    {} $ :style ui/row
                    if focused?
                      div
                        {}
                          :style $ {} $ :cursor :pointer
                          :on-click $ fn (e d!)
                            hint-fn $ Fn respo.schema/RespoEvent
                              Fn *dispatch-op (-> Unit) (:features :io :state)
                              -> Unit
                            d! $ app.schema/Op :paragraph/finish-editing sort-id
                            , &unit
                        comp-i :eye 14 $ hsl 200 80 70
                      div
                        {}
                          :style $ {} $ :cursor :pointer
                          :on-click $ fn (e d!)
                            hint-fn $ Fn respo.schema/RespoEvent
                              Fn *dispatch-op (-> Unit) (:features :io :state)
                              -> Unit
                            d! $ app.schema/Op :paragraph/edit sort-id
                            delay-focus! 400 |.editor-area
                            , &unit
                        comp-i :edit 14 $ hsl 200 80 70
                    space-x 16
                    div
                      {}
                        :style $ {} $ :cursor :pointer
                        :on-click $ fn (e d!)
                          hint-fn $ Fn respo.schema/RespoEvent
                            Fn *dispatch-op (-> Unit) (:features :io :state)
                            -> Unit
                          d! $ app.schema/Op :paragraph/append-to sort-id
                          delay-focus! 400 |.editor-area
                          , &unit
                      comp-i :file-plus 14 $ hsl 200 70 80
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue String (Map Tag app.schema/WireData)
            List $ Map Tag app.schema/WireData
            , Bool (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-previewer $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-previewer (states article focuses members sort-id)
            let
                article-map $ decode-map-as article $ Map Tag app.schema/WireData
                article-title $ read-article-title article
                focuses-map $ decode-map-as focuses $ Map String
                  List $ Map Tag app.schema/WireData
                paragraphs-map $ decode-map-as (required-field article-map :paragraphs)
                  Map String $ Map Tag app.schema/WireData
              div
                {} $ :style $ merge ui/flex ui/column
                  {} (:overflow :auto) (:padding-bottom 20) (:padding-top 32)
                div
                  {} $ :style $ merge ui/column
                    {} (:max-width 960) (:width |96%) (:margin "|0px auto")
                  div
                    {} $ :style ui/row-parted
                    div
                      {} $ :style $ merge ui/row
                        {} $ :align-items :center
                      <> article-title $ {} (:font-family ui/font-fancy) (:font-size 24)
                      space-x 8
                      list->
                        {} $ :style $ merge ui/row
                          {} $ :display :inline-block
                        -> (map-entries members)
                          .map $ fn (entry)
                            [] (:key entry)
                              span
                                {} $ :style $ {} (:margin-right 8)
                                  :color $ hsl 0 0 70
                                match (:value entry)
                                  (:none)
                                    span $ {}
                                  (:some name) (<> name)
                    div
                      {} $ :style ui/row
                      comp-text-viewer article
                      space-x 16
                      button
                        {}
                          :style $ merge style/button $ {}
                          :on-click $ fn (e d!)
                            hint-fn $ Fn respo.schema/RespoEvent
                              Fn *dispatch-op (-> Unit) (:features :io :state)
                              -> Unit
                            d! $ app.schema/Op :paragraph/prepend
                            delay-focus! 400 |.editor-area
                            , &unit
                        <> |Prepend
                  space-y 16
                  list->
                    {} $ :style $ merge ui/flex ui/column
                      {} $ :border $ str "|1px solid " (hsl 0 0 94)
                    -> paragraphs-map (map-entries)
                      .sort-by $ fn (entry)
                        hint-fn $ Fn
                          MapEntry String $ Map Tag app.schema/WireData
                          -> String
                        :key entry
                      .map $ fn (entry)
                        let
                            k $ :key entry
                            paragraph $ :value entry
                          [] k $ comp-paragraph (>> states k) k paragraph
                            .unwrap-or (get focuses-map k)
                              assert-type ([])
                                List $ Map Tag app.schema/WireData
                            option-is? sort-id k
                space-y 300
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue app.schema/WireData app.schema/WireData
            Map Number $ Option String
            Option String
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-text-viewer $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-text-viewer (article)
            let
                article-map $ decode-map-as article $ Map Tag app.schema/WireData
              button
                {}
                  :style $ merge style/button $ {}
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op (-> Unit) (:features :io :state)
                      -> Unit
                    let
                        child $ .unwrap $ window-open |
                        content $ article-text article-map
                        esc $ js-cast escape-html $ Fn String (-> String) (:features :js-ffi)
                        html $ str |<pre> (esc content) |</pre>
                        document $ js-cast (child :document) 'app.ffi.popup/DocumentWriterHost
                      document .write! html
                    , &unit
                <> |Text
          :examples $ []
          :schema $ quote $ Fn app.schema/WireData (-> respo.schema/Component) (:features :io :js-ffi :state)
        'read-focus-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-focus-list (value)
            if (&= value None) ([])
              decode-map-as value $ List $ Map Tag app.schema/WireData
          :examples $ []
          :schema $ quote $ Fn T
            -> $ List $ Map Tag app.schema/WireData
            :generics T
          :tests $ []
            %{} 'TestEntry
              :name |absent-focus-is-empty-and-numeric-session-key-is-preserved
              :code $ quote $ let
                  record $ {} (:sid 7) (:name "|成员🌱")
                assert= ([]) (read-focus-list None)
                assert= ([] record)
                  read-focus-list $ [] record
              :tags $ #{} :projection :unit
            %{} 'TestEntry (:name |rejects-map-instead-of-projected-focus-list)
              :code $ quote $ assert= true
                try
                  do
                    read-focus-list $ {}
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
              :tags $ #{} :projection :unit
        'read-paragraph-content $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-paragraph-content (value)
            let
                value-map $ decode-map-as value $ Map Tag app.schema/WireData
              decode-map-as (required-field value-map :content) 'String
          :examples $ []
          :schema $ quote $ Fn T (-> String) (:generics T)
          :tests $ []
            %{} 'TestEntry (:name |empty-and-unicode-text)
              :code $ quote $ do
                assert= | $ read-paragraph-content $ {} (:content |)
                assert= "|内容🌱" $ read-paragraph-content $ {} (:content "|内容🌱") (:extra false)
              :tags $ #{} :text-boundary :unit
            %{} 'TestEntry (:name |rejects-missing-and-non-text)
              :code $ quote $ do
                assert= true $ try
                  do
                    read-paragraph-content $ {}
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
                assert= true $ try
                  do
                    read-paragraph-content $ {} $ :content 4
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
              :tags $ #{} :text-boundary :unit
        'style-paragraph-drop $ %{} 'CodeEntry (:doc |)
          :code $ quote $ merge ui/column
            decode-map-as
              {} (:background-color :white) (:border-radius |6px) (:margin-bottom 12)
                :border $ str "|1px solid " $ hsl 0 0 90
              Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'style-paragraph-toolbar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ merge ui/row-parted
            decode-map-as
              {} (:padding "|4px 8px") (:cursor :move) (:min-height 40)
              Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'supprted-langs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def supprted-langs
            {} (|clojure |clojure) (|javascript |javascript) (|js |javascript) (|bash |bash)
          :examples $ []
          :schema $ quote $ Map String String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.previewer
          :require
            app.decode :refer $ required-field option-is?
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> >> list-> span div button textarea
            respo-md.comp.md :refer $ comp-md-block
            respo.comp.space :refer $ space-x space-y
            app.style :as style
            |highlight.js/lib/core :default hljs
            |escape-html :default escape-html
            clojure.string :as string
            app.util :refer $ delay-focus!
            feather.core :refer $ comp-i
            app.ffi.highlight :refer $ HighlightHost HighlightResultHost
            app.ffi.popup :refer $ DocumentWriterHost
            js-ffi.browser :refer $ window-open
            app.comp.articles :refer $ read-article-title read-focus-name
            app.comp.editor-toolbar :refer $ ToolbarDragProps
    'app.comp.profile $ %{} 'FileEntry
      :defs $ {} $ 'comp-profile
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-profile (user members)
            let
                user-map $ decode-map-as user $ Map Tag app.schema/WireData
                user-name $ match (app.decode/optional-wire-field user-map :name)
                  (:some raw) (decode-map-as raw String)
                  (:none) |
              div
                {} $ :style $ merge ui/flex
                  {} $ :padding 16
                div
                  {} $ :style $ {} (:font-family ui/font-fancy) (:font-size 32) (:font-weight 100)
                  <> $ str "|Hello! " user-name
                space-y 16
                div
                  {} $ :style ui/row
                  <> |Members:
                  space-x 8
                  list->
                    {} $ :style ui/row
                    -> (map-entries members)
                      .map $ fn (entry)
                        [] (:key entry)
                          div
                            {} $ :style $ {} (:padding "|0 8px")
                              :border $ str "|1px solid " $ hsl 0 0 80
                              :border-radius |16px
                              :margin "|0 4px"
                            match (:value entry)
                              (:none)
                                span $ {}
                              (:some name) (<> name)
                space-y 48
                div ({})
                  button
                    {}
                      :style $ merge ui/button
                      :on-click $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op (-> Unit) (:features :io :state)
                          -> Unit
                        let
                            now-fn $ js-cast js/Date.now $ Fn (-> Number) (:features :js-ffi)
                            replace-fn $ js-cast js/location.replace $ Fn String (-> Unit) (:features :js-ffi)
                          replace-fn $ str js/location.origin |?time= $ now-fn
                        , &unit
                    <> |Refresh
                  space-x 8
                  button
                    {}
                      :style $ merge ui/button $ {} (:color :red) (:border-color :red)
                      :on-click $ fn (e dispatch!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op (-> Unit) (:features :io :state)
                          -> Unit
                        dispatch! $ app.schema/Op :user/log-out
                        storage-remove! $ :storage-key config/site
                        , &unit
                    <> "|Log out"
          :examples $ []
          :schema $ quote $ Fn schema/WireData
            Map Number $ Option String
            -> respo.schema/Component
            :features :io :js-ffi :state
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.profile
          :require
            app.decode :refer $ field-or
            respo-ui.core :refer $ hsl
            app.schema :as schema
            respo-ui.core :as ui
            respo.core :refer $ defcomp list-> <> span button div a
            respo.comp.space :refer $ space-x space-y
            app.style :as style
            app.config :as config
            js-ffi.browser :refer $ storage-remove!
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'SiteConfig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct SiteConfig (:port Number) (:title String) (:icon String) (:theme String) (:storage-key String) (:storage-file String)
          :examples $ []
          :schema $ quote StructDef
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $
              get-env |mode
              , .unwrap-or |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            SiteConfig :port 11003 :title |Table2 :icon |http://cdn.tiye.me/logo/topix.png :theme |#eeeeff :storage-key |table2 :storage-file |storage.cirru
          :examples $ []
          :schema $ quote SiteConfig
          :tests $ [] $ %{} 'TestEntry (:name |preserves-original-site-values)
            :code $ quote $ do
              assert= 11003 $ :port site
              assert= |Table2 $ :title site
              assert= |http://cdn.tiye.me/logo/topix.png $ :icon site
              assert= |#eeeeff $ :theme site
              assert= |table2 $ :storage-key site
              assert= |storage.cirru $ :storage-file site
            :tags $ #{} :site-config :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.decode $ %{} 'FileEntry
      :defs $ {}
        'edn->dynamic $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn->dynamic (v)
            match v
              (:nil) None
              (:bool b) b
              (:number n) n
              (:string s) s
              (:tag t) (to-tag t)
              (:symbol s) s
              (:list xs) (map xs edn->dynamic)
              (:set xs) (map xs edn->dynamic)
              (:map m)
                let
                    init $ {}
                  foldl (map-entries m) init $ fn (acc pair)
                    assoc acc
                      edn->dynamic $ :key pair
                      edn->dynamic $ :value pair
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Dynamic) (:open :decode)
        'field-is? $ %{} 'CodeEntry
          :doc "|True when the map holds the key with a value equal to expected; a missing key is never equal."
          :code $ quote $ defn field-is? (m k expected)
            match (get m k)
              (:some value) (&= value expected)
              (:none) false
          :examples $ []
          :schema $ quote $ Fn (Map K V) K V (-> Bool) (:generics K V)
          :tests $ [] $ %{} 'TestEntry (:name |missing-never-matches)
            :code $ quote $ do
              assert= true $ field-is?
                {} $ :kind :patch
                , :kind :patch
              assert= false $ field-is?
                {} $ :kind :other
                , :kind :patch
              assert= false $ field-is? ({}) :kind :patch
              assert= false $ field-is?
                decode-map-as
                  {} $ :kind None
                  Map Tag Dynamic
                , :kind :patch
            :tags $ #{} :decode :unit
        'field-or $ %{} 'CodeEntry
          :doc "|Read a field that has a natural default: a missing key or an explicit nil value both give the fallback."
          :code $ quote $ defn field-or (m k fallback)
            .unwrap-or (optional-field m k) fallback
          :examples $ []
          :schema $ quote $ Fn (Map K V) K V (-> V) (:generics K V)
          :tests $ [] $ %{} 'TestEntry (:name |missing-and-nil-use-default)
            :code $ quote $ do
              assert= 1 $ field-or
                {} $ :a 1
                , :a 0
              assert= 0 $ field-or
                decode-map-as
                  {} $ :a None
                  Map Tag Dynamic
                , :a 0
              assert= 0 $ field-or ({}) :a 0
              assert= false $ field-or
                {} $ :a false
                , :a true
            :tags $ #{} :decode :unit
        'option-is? $ %{} 'CodeEntry
          :doc "|True when the Option holds a value equal to expected."
          :code $ quote $ defn option-is? (value expected)
            match value
              (:some inner) (= inner expected)
              (:none) false
          :examples $ []
          :schema $ quote $ Fn (Option T) T (-> Bool) (:generics T)
            :where $ T Eq
          :tests $ [] $ %{} 'TestEntry (:name |compares-payload)
            :code $ quote $ do
              assert= true $ option-is? (Some 27) 27
              assert= false $ option-is? (Some 13) 27
              assert= false $ option-is? None 27
            :tags $ #{} :decode :unit
        'optional-field $ %{} 'CodeEntry
          :doc "|Read a field whose absence matters. Untyped server maps encode absence either as a missing key or as an explicit nil value, so both become Option :none."
          :code $ quote $ defn optional-field (m k)
            match (get m k)
              (:some value)
                if (&= value None) None $ Some value
              (:none) None
          :examples $ []
          :schema $ quote $ Fn (Map K V) K
            -> $ Option V
            :generics K V
          :tests $ [] $ %{} 'TestEntry (:name |missing-and-nil-are-absent)
            :code $ quote $ do
              assert= (Some 1)
                optional-field
                  {} $ :a 1
                  , :a
              assert= (Some false)
                optional-field
                  {} $ :a false
                  , :a
              assert= None $ optional-field
                {} $ :a None
                , :a
              assert= None $ optional-field ({}) :a
            :tags $ #{} :decode :unit
        'optional-wire $ %{} 'CodeEntry
          :doc "|Project absence to the legacy wire nil at serialization and patch boundaries."
          :code $ quote $ defn optional-wire (value)
            match value
              (:some item) item
              (:none) None
          :examples $ []
          :schema $ quote $ Fn (Option T) (-> Dynamic) (:generics T) (:open :decode)
        'optional-wire-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn optional-wire-field (m k)
            match (get m k)
              (:some value)
                if
                  = value $ assert-type None app.schema/WireData
                  , None $ Some value
              (:none) None
          :examples $ []
          :schema $ quote $ Fn (Map Tag app.schema/WireData) Tag
            -> $ Option app.schema/WireData
        'parse-edn-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-edn-map (text)
            match (edn:parse text)
              (:ok v)
                match v
                  (:map _)
                    Result :ok $ decode-map-as (edn->dynamic v) (Map Tag Dynamic)
                  _ $ Result :err "|Expected Cirru EDN map"
              (:err msg) (Result :err msg)
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result (Map Tag Dynamic) String
            :open :decode
        'present? $ %{} 'CodeEntry
          :doc "|True when an Option holds a non-nil value, for Options produced by get/update-in over untyped maps."
          :code $ quote $ defn present? (value)
            match value
              (:some inner)
                not $ &= inner None
              (:none) false
          :examples $ []
          :schema $ quote $ Fn (Option T) (-> Bool) (:generics T)
          :tests $ [] $ %{} 'TestEntry (:name |nil-inside-some-is-not-present)
            :code $ quote $ do
              assert= true $ present? $ Some |k
              assert= false $ present? $ Some None
              assert= false $ present? None
            :tags $ #{} :decode :unit
        'read-article-paragraphs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-article-paragraphs (db article-id)
            match (get db :articles)
              (:none) ({})
              (:some articles-raw)
                match
                  get
                    decode-map-as articles-raw $ Map String Dynamic
                    , article-id
                  (:none) ({})
                  (:some article-raw)
                    let
                        article $ decode-map-as article-raw $ Map Tag Dynamic
                      decode-map-as
                        .unwrap-or (get article :paragraphs) ({})
                        Map String $ Map Tag Dynamic
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String
            -> $ Map String $ Map Tag Dynamic
            :open :decode
        'read-member-names $ %{} 'CodeEntry
          :doc "|Decode names on the existing wire into optional strings without changing session keys."
          :code $ quote $ defn read-member-names (value)
            filter-map-kv
              decode-map-as value $ Map Number app.schema/WireData
              fn (session-id raw)
                hint-fn $ Fn Number app.schema/WireData $ ->
                  MapEntryDecision Number $ Option String
                MapEntryDecision :keep session-id $ match raw
                  (String name) (Some name)
                  (Option opt) opt
                  _ $ raise "|Expected string member name"
          :examples $ []
          :schema $ quote $ Fn T
            -> $ Map Number $ Option String
            :generics T
          :tests $ []
            %{} 'TestEntry
              :name |numeric-session-keys-preserve-string-and-absent-names
              :code $ quote $ let
                  value $ {} (7 "|成员🌱") (0 None) (8 |)
                assert=
                  {}
                    7 $ Some "|成员🌱"
                    0 None
                    8 $ Some |
                  read-member-names value
              :tags $ #{} :projection :unit
            %{} 'TestEntry (:name |rejects-string-session-key-without-coercion)
              :code $ quote $ assert= true
                try
                  do
                    read-member-names $ {} $ |7 "|成员"
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
              :tags $ #{} :projection :unit
        'read-message-id $ %{} 'CodeEntry
          :doc "|Read the String ID from a legacy notification payload, allowing extra metadata."
          :code $ quote $ defn read-message-id (payload)
            decode-map-as (required-field payload :id) 'String
          :examples $ []
          :schema $ quote $ Fn (Map Tag V) (-> String) (:generics V)
        'read-session-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-session-field (db sid k)
            match (get db :sessions)
              (:none) None
              (:some sessions-raw)
                match
                  get
                    decode-map-as sessions-raw $ Map Number Dynamic
                    , sid
                  (:none) None
                  (:some session-raw)
                    optional-field
                      decode-map-as session-raw $ Map Tag Dynamic
                      , k
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) Number Tag
            -> $ Option Dynamic
            :open :decode
        'required-field $ %{} 'CodeEntry
          :doc "|Read a field the producer always sends. A missing key raises with the field name; a present value, even nil, is returned for the caller to decode."
          :code $ quote $ defn required-field (m k)
            match (get m k)
              (:some value) value
              (:none)
                raise $ str "|missing required field " k
          :examples $ []
          :schema $ quote $ Fn (Map K V) K (-> V) (:generics K V)
          :tests $ [] $ %{} 'TestEntry (:name |present-values-pass-and-missing-raises)
            :code $ quote $ do
              assert= 1 $ required-field
                {} $ :a 1
                , :a
              assert= None $ required-field
                {} $ :a None
                , :a
              assert= true $ try
                do
                  required-field ({}) :a
                  , false
                fn (message)
                  hint-fn $ Fn String $ -> Bool
                  , true
            :tags $ #{} :decode :unit
        'twig-key->wire-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-key->wire-data (k)
            match k
              (:tag t)
                assert-type (to-tag t) app.schema/WireData
              (:string s) (assert-type s app.schema/WireData)
              (:number n) (assert-type n app.schema/WireData)
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigKey (-> app.schema/WireData)
        'twig-val->wire-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-val->wire-data (v)
            match v
              (:nil) (assert-type None app.schema/WireData)
              (:bool b) (assert-type b app.schema/WireData)
              (:number n) (assert-type n app.schema/WireData)
              (:string s) (assert-type s app.schema/WireData)
              (:tag t)
                assert-type (to-tag t) app.schema/WireData
              (:list xs)
                assert-type (map xs twig-val->wire-data) app.schema/WireData
              (:map entries)
                let
                    init $ assert-type ({}) (Map app.schema/WireData app.schema/WireData)
                    m $ foldl entries init $ fn (acc entry)
                      hint-fn $ Fn (Map app.schema/WireData app.schema/WireData) edn-diff/TwigEntry $ -> (Map app.schema/WireData app.schema/WireData)
                      let
                          k $ :key entry
                          val $ :val entry
                        match k
                          (:tag _)
                            match val
                              (:nil) acc
                              _ $ assoc acc (twig-key->wire-data k) (twig-val->wire-data val)
                          _ $ assoc acc (twig-key->wire-data k) (twig-val->wire-data val)
                  assert-type m app.schema/WireData
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal (-> app.schema/WireData)
        'twig-val->wire-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-val->wire-map (v)
            match v
              (:map entries)
                let
                    init $ assert-type ({}) (Map Tag app.schema/WireData)
                  Result :ok $ foldl entries init $ fn (acc entry)
                    hint-fn $ Fn (Map Tag app.schema/WireData) edn-diff/TwigEntry $ -> (Map Tag app.schema/WireData)
                    match (:key entry)
                      (:tag t)
                        match (:val entry)
                          (:nil) acc
                          _ $ assoc acc (to-tag t)
                            twig-val->wire-data $ :val entry
                      _ acc
              _ $ Result :err "|Expected TwigVal :map for store"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result (Map Tag app.schema/WireData) String
        'update-article $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn update-article (db article-id f)
            let
                articles $ decode-map-as
                  .unwrap-or (get db :articles) ({})
                  Map String Dynamic
                article $ decode-map-as
                  .unwrap-or (get articles article-id) ({})
                  Map Tag Dynamic
              assoc db :articles $ assoc articles article-id $ f article
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String
            Fn (Map Tag Dynamic)
              -> $ Map Tag Dynamic
            -> $ Map Tag Dynamic
            :open :decode
        'update-article-paragraphs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn update-article-paragraphs (db article-id f)
            update-article db article-id $ fn (article)
              let
                  paragraphs $ decode-map-as
                    .unwrap-or (get article :paragraphs) ({})
                    Map String Dynamic
                assoc article :paragraphs $ f paragraphs
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String
            Fn (Map String Dynamic)
              -> $ Map String Dynamic
            -> $ Map Tag Dynamic
            :open :decode
        'update-session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn update-session (db sid f)
            let
                sessions $ decode-map-as
                  .unwrap-or (get db :sessions) ({})
                  Map Number Dynamic
                session $ decode-map-as
                  .unwrap-or (get sessions sid) ({})
                  Map Tag Dynamic
              assoc db :sessions $ assoc sessions sid $ f session
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) Number
            Fn (Map Tag Dynamic)
              -> $ Map Tag Dynamic
            -> $ Map Tag Dynamic
            :open :decode
      :ns $ %{} 'NsEntry
        :doc "|Field readers for untyped EDN maps crossing the client/server boundary."
        :code $ quote $ ns app.decode
          :require $ recollect.edn-diff :as edn-diff
    'app.ffi.highlight $ %{} 'FileEntry
      :defs $ {}
        'HighlightHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait HighlightHost
            .register-language! $ Fn app.ffi.highlight/HighlightHost String JsObject $ -> Unit
            .highlight $ Fn app.ffi.highlight/HighlightHost String String $ -> app.ffi.highlight/HighlightResultHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :register-language! |registerLanguage
          :schema $ quote Trait
        'HighlightResultHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait HighlightResultHost (:value 'String)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.ffi.highlight
    'app.ffi.popup $ %{} 'FileEntry
      :defs $ {} $ 'DocumentWriterHost
        %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait DocumentWriterHost
            .write! $ Fn app.ffi.popup/DocumentWriterHost String $ -> Unit
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :write! |write
          :schema $ quote Trait
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.ffi.popup
    'app.ffi.url $ %{} 'FileEntry
      :defs $ {}
        'ParsedUrlHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait ParsedUrlHost (:query 'app.ffi.url/QueryHost)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
        'QueryHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait QueryHost (:host 'String) (:port 'String)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.ffi.url
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'ArticleTitle $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ArticleTitle (:id String) (:title String)
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) respo.schema/StateValue
            :effect/connect
            :session/connect
            :session/disconnect
            :session/remove-message String
            :session/view-article String
            :user/log-in $ List String
            :user/sign-up $ List String
            :user/log-out
            :router/change $ Map Tag Tag
            :paragraph/prepend
            :paragraph/append-to String
            :paragraph/content app.schema/ParagraphContent
            :paragraph/remove String
            :paragraph/move $ Map Tag String
            :paragraph/edit String
            :paragraph/finish-editing String
            :article/create String
            :article/remove-one String
            :article/title app.schema/ArticleTitle
          :examples $ []
          :schema $ quote EnumDef
        'OpPayload $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion OpPayload String (List String) (Map Tag app.schema/WireField)
          :examples $ []
          :schema $ quote UnionDef
        'ParagraphContent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ParagraphContent (:id String) (:time Number) (:text String)
          :examples $ []
          :schema $ quote StructDef
        'ServerOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ServerOp (:generics T) (:session/connect T) (:session/disconnect T) (:session/remove-message T) (:user/log-in T) (:user/sign-up T) (:user/log-out T) (:session/view-article T) (:router/change T) (:paragraph/prepend T) (:paragraph/append-to T) (:paragraph/content T) (:paragraph/remove T) (:paragraph/move T) (:paragraph/edit T) (:paragraph/finish-editing T) (:article/create T) (:article/remove-one T) (:article/title T) (:reel/reset T) (:reel/merge T) (:unknown T)
          :examples $ []
          :schema $ quote EnumDef
        'WireData $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion WireData Bool Number String Tag Symbol (Option String) (List app.schema/WireData) (Set app.schema/WireData) (Map app.schema/WireData app.schema/WireData)
          :examples $ []
          :schema $ quote UnionDef
        'WireField $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion WireField String Number Tag
          :examples $ []
          :schema $ quote UnionDef
        'article $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def article
            {} (:id None)
              :paragraphs $ noted paragraph $ {}
              :title |
          :examples $ []
          :schema $ quote $ Map Tag WireData
        'database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def database
            {}
              :sessions $ noted session $ {}
              :users $ noted user $ {}
              :articles $ noted article $ {}
          :examples $ []
          :schema $ quote $ Map Tag WireData
        'make-server-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn make-server-op (op op-data)
            match op
              :session/connect $ ServerOp :session/connect op-data
              :session/disconnect $ ServerOp :session/disconnect op-data
              :session/remove-message $ ServerOp :session/remove-message op-data
              :user/log-in $ ServerOp :user/log-in op-data
              :user/sign-up $ ServerOp :user/sign-up op-data
              :user/log-out $ ServerOp :user/log-out op-data
              :session/view-article $ ServerOp :session/view-article op-data
              :router/change $ ServerOp :router/change op-data
              :paragraph/prepend $ ServerOp :paragraph/prepend op-data
              :paragraph/append-to $ ServerOp :paragraph/append-to op-data
              :paragraph/content $ ServerOp :paragraph/content op-data
              :paragraph/remove $ ServerOp :paragraph/remove op-data
              :paragraph/move $ ServerOp :paragraph/move op-data
              :paragraph/edit $ ServerOp :paragraph/edit op-data
              :paragraph/finish-editing $ ServerOp :paragraph/finish-editing op-data
              :article/create $ ServerOp :article/create op-data
              :article/remove-one $ ServerOp :article/remove-one op-data
              :article/title $ ServerOp :article/title op-data
              :reel/reset $ ServerOp :reel/reset op-data
              :reel/merge $ ServerOp :reel/merge op-data
              _ $ ServerOp :unknown op-data
          :examples $ []
          :schema $ quote $ Fn Tag T
            -> $ ServerOp T
            :generics T
        'notification $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def notification
            {} (:id None) (:kind None) (:text None)
          :examples $ []
          :schema $ quote $ Map Tag WireData
        'paragraph $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def paragraph
            {} (:id None) (:content |) (:time None)
          :examples $ []
          :schema $ quote $ Map Tag WireData
        'read-patch-changes $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-patch-changes (value)
            match value
              (:list raw-ops)
                match (edn-diff/edn->twig-changes raw-ops)
                  (:ok changes) changes
                  (:err msg) (raise msg)
              _ $ raise "|Expected EdnValue :list for patch changes"
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ List edn-diff/TwigChange
          :tests $ []
            %{} 'TestEntry (:name |patch-empty-and-valid-enums)
              :code $ quote $ let
                  expected $ []
                    edn-diff/TwigChange :replace $ edn-diff/TwigVal :map $ []
                      edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |title) :val $ edn-diff/TwigVal :string "|正文🐈"
                    edn-diff/TwigChange :vec-drop 0
                  wire $ match
                    edn:parse $ &str:concat "|[] " $ edn-diff/join-spaces
                      edn-diff/fmt-change-list expected 0 (&list:count expected) ([])
                    (:ok v) v
                    (:err msg) (raise msg)
                assert= ([])
                  read-patch-changes $ EdnValue :list $ []
                assert= expected $ read-patch-changes wire
              :tags $ #{} :input-boundary :unit
            %{} 'TestEntry (:name |patch-rejects-invalid-shape-before-applying)
              :code $ quote $ let
                  rejected? $ fn (value)
                    hint-fn $ Fn EdnValue $ -> Bool
                    try
                      do (read-patch-changes value) false
                      fn (message)
                        hint-fn $ Fn String $ -> Bool
                        , true
                assert= true $ rejected? $ EdnValue :map ({})
                assert= true $ rejected? $ EdnValue :list
                  [] $ EdnValue :number 42
                assert= true $ rejected? $ EdnValue :list
                  [] $ EdnValue :list $ [] (EdnValue :tag |unknown) (EdnValue :nil)
                assert= true $ rejected? $ EdnValue :list
                  [] $ EdnValue :list $ [] (EdnValue :tag |vec-drop) (EdnValue :string |not-a-number)
              :tags $ #{} :input-boundary :unit
            %{} 'TestEntry (:name |patch-reifies-real-edn-wire-enums)
              :code $ quote $ let
                  original $ []
                    edn-diff/TwigChange :replace $ edn-diff/TwigVal :map $ []
                      edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |title) :val $ edn-diff/TwigVal :string "|正文🐈"
                    edn-diff/TwigChange :update (edn-diff/TwigKey :tag |sessions)
                      edn-diff/TwigChange :update (edn-diff/TwigKey :number 42)
                        edn-diff/TwigChange :update (edn-diff/TwigKey :tag |messages)
                          edn-diff/TwigChange :map-splice
                            [] $ edn-diff/TwigKey :string |old
                            [] $ edn-diff/TwigEntry :key (edn-diff/TwigKey :string |new) :val $ edn-diff/TwigVal :map
                              [] $ edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |text) :val $ edn-diff/TwigVal :string "|消息"
                  wire $ match
                    edn:parse $ &str:concat "|[] " $ edn-diff/join-spaces
                      edn-diff/fmt-change-list original 0 (&list:count original) ([])
                    (:ok v) v
                    (:err msg) (raise msg)
                assert= original $ read-patch-changes wire
              :tags $ #{} :input-boundary :unit
        'router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def router
            {} (:name None) (:title None)
              :data $ {}
              :router None
          :examples $ []
          :schema $ quote $ Map Tag WireData
        'session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def session
            {} (:user-id None) (:id None) (:nickname None)
              :router $ {} (:name :home)
                :data $ {}
              :messages $ {}
              :paragraph-id None
              :article-id None
          :examples $ []
          :schema $ quote $ Map Tag WireData
        'user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def user
            {} (:name None) (:id None) (:nickname None) (:avatar None) (:password None)
          :examples $ []
          :schema $ quote $ Map Tag WireData
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
          :require $ recollect.edn-diff :as edn-diff
    'app.server $ %{} 'FileEntry
      :defs $ {}
        '*client-caches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *client-caches ({})
          :examples $ []
          :schema $ quote $ Ref (Map Number edn-diff/TwigVal)
        '*initial-db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *initial-db schema/database
          :examples $ []
          :schema $ quote $ Ref (Map Tag Dynamic) (:open :decode)
        '*reader-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reader-reel @*reel
          :examples $ []
          :schema $ quote $ Ref
            ReelState $ Map Tag Dynamic
            :open :decode
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel
            ReelState :base @*initial-db :db @*initial-db :records ([]) :merged? false
          :examples $ []
          :schema $ quote $ Ref
            ReelState $ Map Tag Dynamic
            :open :decode
        'action-data-from-wire $ %{} 'CodeEntry
          :doc "|Wire decoder for the op payload sent by app.client/encode-op-payload. Updaters take nil op-data for payload-less ops such as :user/log-out, so a missing :data key decodes to nil as well."
          :code $ quote $ defn action-data-from-wire (action)
            app.decode/optional-wire $ get action :data
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) (-> Dynamic) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |payload-or-nil)
            :code $ quote $ do
              assert= |p $ action-data-from-wire $ {} (:kind :op) (:data |p)
              assert= None $ action-data-from-wire $ {} (:kind :op)
            :tags $ #{} :input-boundary :unit
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op op-data sid)
            let
                op-id $ generate-id!
                op-time $ calcit.std.date/get-timestamp $ get-time!
              if config/dev? $ println |Dispatch! (str op) op-data sid
              if (= op :effect/persist) (persist-db!)
                reset! *reel $ reel-reducer @*reel updater (schema/make-server-op op op-data) sid op-id op-time config/dev?
              , &unit
          :examples $ []
          :schema $ quote $ Fn Tag Dynamic Number (-> Unit) (:features :io :state) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |unit-result-preserves-state-transition)
            :code $ quote $ let
                reel-before @*reel
                dispatch-result $ dispatch! :unknown None 42
                reel-after @*reel
              reset! *reel reel-before
              assert= &unit dispatch-result
              assert= (:db reel-before) (:db reel-after)
              assert=
                if config/dev?
                  inc $ count $ :records reel-before
                  count $ :records reel-before
                count $ :records reel-after
            :tags $ #{} :server-effect :unit
        'dynamic->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dynamic->twig-val (v)
            cond
                &= v None
                edn-diff/TwigVal :nil
              (bool? v)
                edn-diff/TwigVal :bool $ decode-map-as v 'Bool
              (number? v)
                edn-diff/TwigVal :number $ decode-map-as v 'Number
              (string? v)
                edn-diff/TwigVal :string $ decode-map-as v 'String
              (tag? v)
                edn-diff/TwigVal :tag $ slice
                  str $ decode-map-as v Tag
                  , 1
              (list? v)
                edn-diff/TwigVal :list $ map
                  decode-map-as v $ List Dynamic
                  , dynamic->twig-val
              (map? v)
                let
                    m $ decode-map-as v $ Map Dynamic Dynamic
                    init $ []
                  edn-diff/TwigVal :map $ foldl (map-entries m) init $ fn (acc pair)
                    let
                        raw-k $ :key pair
                        k $ cond
                            tag? raw-k
                            edn-diff/TwigKey :tag $ slice
                              str $ decode-map-as raw-k Tag
                              , 1
                          (string? raw-k)
                            edn-diff/TwigKey :string $ decode-map-as raw-k 'String
                          (number? raw-k)
                            edn-diff/TwigKey :number $ decode-map-as raw-k 'Number
                          true $ raise $ str "|Unsupported TwigKey: " raw-k
                      append acc $ edn-diff/TwigEntry :key k :val $ dynamic->twig-val (:value pair)
              true $ match
                try-decode-map-as v $ Option Dynamic
                (:ok opt)
                  match opt
                    (:some inner) (dynamic->twig-val inner)
                    (:none) (edn-diff/TwigVal :nil)
                (:err _)
                  raise $ str "|Unsupported TwigVal: " v
          :examples $ []
          :schema $ quote $ Fn Dynamic (-> edn-diff/TwigVal) (:open :decode)
        'get-backup-path! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-backup-path! ()
            let
                now $ extract-time $ get-time!
              join-path $ [] calcit-dirname |backups
                str $ required-field now :month
                str (required-field now :day) |-snapshot.cirru
          :examples $ []
          :schema $ quote $ Fn (-> String)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            when
              path-exists? $ dbg storage-file
              do (println "|Found local EDN data")
                match
                  app.decode/parse-edn-map $ read-file storage-file
                  (:ok parsed)
                    let
                        loaded $ merge schema/database parsed
                      reset! *initial-db loaded
                      reset! *reel $ ReelState :base loaded :db loaded :records ([]) :merged? false
                      reset! *reader-reel @*reel
                  (:err err) (raise err)
            let
                port $ let
                    default-port $ assert-type (:port config/site) Number
                  match (get-env |port)
                    (:some raw)
                      result:unwrap-or (parse-float raw) default-port
                    (:none) default-port
              run-server! port
              println $ str "|Server started on port:" port
            ; "|init it before doing multi-threading"
            identity @*reader-reel
            set-interval! 200 $ fn () $ render-loop!
            set-interval! 600000 $ fn () $ persist-db!
            on-control-c on-exit!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state) (:open :decode)
        'on-exit! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-exit! () (persist-db!) (; println "|exit code is...") (quit! 0)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'persist-db! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-db! ()
            let
                file-content $ format-cirru-edn $ assoc (:db @*reel) :sessions ({})
                storage-path storage-file
                backup-path $ get-backup-path!
              check-write-file! storage-path file-content
              check-write-file! backup-path file-content
              , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println "|Code updated..")
            if (not config/dev?) (raise "|reloading only happens in dev mode")
            reset! *reel $ refresh-reel @*reel
              assert-type @*initial-db $ Map Tag Dynamic
              , replay-updater
            sync-clients! @*reader-reel
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state) (:open :decode)
        'render-loop! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-loop! ()
            when
              not $ identical? @*reader-reel @*reel
              reset! *reader-reel @*reel
              sync-clients! @*reader-reel
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
          :tests $ [] $ %{} 'TestEntry (:name |unchanged-reel-still-returns-unit)
            :code $ quote $ let
                original @*reader-reel
              reset! *reader-reel @*reel
              assert= &unit $ render-loop!
              assert= true $ identical? @*reader-reel @*reel
              reset! *reader-reel original
            :tags $ #{} :server-effect :unit
        'replay-updater $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn replay-updater (db op sid op-id op-time)
            if (enum? op)
              updater db op (decode-map-as sid 'Number) (decode-map-as op-id 'String) (decode-map-as op-time 'Number)
              raise "|replay operation must be an Enum"
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) Operation SessionId OperationId OperationTime
            -> $ Map Tag Dynamic
            :generics Operation SessionId OperationId OperationTime
            :features :io
            :open :decode
        'run-server! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-server! (port)
            wss-serve! (&{} :port port)
              fn (data)
                match data
                  (:connect sid)
                    do (dispatch! :session/connect None sid) (println "|New client.")
                  (:message sid msg)
                    match (app.decode/parse-edn-map msg)
                      (:ok action)
                        if (field-is? action :kind :op)
                          dispatch!
                            decode-map-as (required-field action :op) 'Tag
                            action-data-from-wire action
                            , sid
                          println "|unknown action:" action
                      (:err err) (println "|Invalid client message:" err)
                  (:disconnect sid)
                    do (println "|Client closed!") (dispatch! :session/disconnect None sid)
                  _ $ println "|unknown data:" data
          :examples $ []
          :schema $ quote $ Fn Number (-> FfiTask) (:features :io :state) (:open :decode)
        'storage-file $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def storage-file
            if (empty? calcit-dirname)
              str calcit-dirname $ :storage-file config/site
              str calcit-dirname |/ $ :storage-file config/site
          :examples $ []
          :schema $ quote String
        'sync-clients! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sync-clients! (reel)
            wss-each! $ fn (sid)
              let
                  reel-state reel
                  db $ :db reel-state
                  records $ :records reel-state
                  session $ match (get db :sessions)
                    (:some sessions-raw)
                      get
                        decode-map-as sessions-raw $ Map Number Dynamic
                        , sid
                    (:none) None
                  new-store $ twig-container db session records
                  new-twig $ dynamic->twig-val new-store
                  old-twig $ match (get @*client-caches sid)
                    (:some prev) prev
                    (:none) (edn-diff/TwigVal :nil)
                  changes $ edn-diff/diff-twig-val old-twig new-twig
                when
                  not $ empty? changes
                  wss-send! sid $ &str:concat "|{} (:kind :patch) (:data ([] " $ &str:concat
                    edn-diff/join-spaces $ edn-diff/fmt-change-list changes 0 (&list:count changes) ([])
                    , "|))"
                  swap! *client-caches assoc sid new-twig
              , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn
            ReelState $ Map Tag Dynamic
            -> Unit
            :features :io :state
            :open :decode
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.server
          :require (app.schema :as schema)
            app.decode :refer $ required-field field-is?
            app.updater :refer $ updater
            cumulo-reel.core :refer $ reel-reducer refresh-reel reel-schema ReelState
            app.config :as config
            app.twig.container :refer $ twig-container
            wss.core :refer $ wss-serve! wss-send! wss-each!
            app.$meta :refer $ calcit-dirname
            calcit.std.fs :refer $ path-exists? check-write-file!
            calcit.std.time :refer $ set-interval!
            calcit.std.date :refer $ Date get-time! extract-time
            calcit.std.path :refer $ join-path
            recollect.edn-diff :as edn-diff
    'app.style $ %{} 'FileEntry
      :defs $ {}
        'button $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def button
            merge ui/button $ {} (:background-color :white) (:border "|1px solid #ccc") (:color |#ccc) (:border-radius |16px)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def link
            {} (:text-decoration :underline) (:cursor :pointer)
              :color $ hsl 240 80 80
              :font-family ui/font-fancy
          :examples $ []
          :schema $ quote $ Map Tag respo.schema/CssValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.style
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
    'app.twig.container $ %{} 'FileEntry
      :defs $ {}
        'paragraph-id-to-wire $ %{} 'CodeEntry
          :doc "|Wire encoder: the article route data carries :paragraph-id nil when the session is not editing, matching the session schema."
          :code $ quote $ defn paragraph-id-to-wire (session-map)
            app.decode/optional-wire $ get session-map :paragraph-id
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) (-> Dynamic) (:open :decode)
        'read-session-user-name $ %{} 'CodeEntry
          :doc "|Name of the user logged in on a session; guests and unknown users are absent."
          :code $ quote $ defn read-session-user-name (users session-map)
            match (optional-field session-map :user-id)
              (:some user-id) (read-user-name users user-id)
              (:none) None
          :examples $ []
          :schema $ quote $ Fn
            Map String $ Map Tag FieldValue
            Map Tag SessionValue
            -> $ Option String
            :generics FieldValue SessionValue
          :tests $ [] $ %{} 'TestEntry (:name |guest-and-member-sessions)
            :code $ quote $ let
                users $ {} $ |u
                  {} $ :name "|用户🐈"
              assert= (Some "|用户🐈")
                read-session-user-name users $ {} $ :user-id |u
              assert= None $ read-session-user-name users $ decode-map-as
                {} $ :user-id None
                Map Tag Dynamic
              assert= None $ read-session-user-name users $ {}
            :tags $ #{} :projection :unit
        'read-user-name $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-user-name (users user-id)
            if (&= user-id None) None $ let
                id $ decode-map-as user-id 'String
              match (get users id)
                (:none) None
                (:some user-map)
                  match (optional-field user-map :name)
                    (:none) None
                    (:some value)
                      Some $ decode-map-as value 'String
          :examples $ []
          :schema $ quote $ Fn
            Map String $ Map Tag FieldValue
            , UserId
              -> $ Option String
              :generics FieldValue UserId
          :tests $ []
            %{} 'TestEntry (:name |user-name-preserves-guest-missing-and-unicode)
              :code $ quote $ let
                  users $ decode-map-as
                    {}
                      |u $ {} $ :name "|用户🐈"
                      |empty $ {} $ :name None
                    Map String $ Map Tag Dynamic
                assert= None $ read-user-name users None
                assert= None $ read-user-name users |missing
                assert= None $ read-user-name users |empty
                assert= (Some "|用户🐈") (read-user-name users |u)
              :tags $ #{} :projection :unit
            %{} 'TestEntry (:name |user-name-rejects-invalid-id-and-name)
              :code $ quote $ let
                  rejected? $ fn (users id)
                    hint-fn $ Fn
                      Map String $ Map Tag Dynamic
                      , Dynamic $ -> Bool
                    try
                      do (read-user-name users id) false
                      fn (message)
                        hint-fn $ Fn String $ -> Bool
                        , true
                assert= true $ rejected? ({}) 42
                assert= true $ rejected?
                  {} $ |u $ {} (:name 42)
                  , |u
              :tags $ #{} :projection :unit
        'twig-articles $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-articles (articles)
            filter-map-kv
              decode-map-as articles $ Map String $ Map Tag Dynamic
              fn (k v)
                MapEntryDecision :keep k $ dissoc v :paragraphs
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Map String $ Map Tag Dynamic
            :generics Input
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |keeps-summary-fields)
            :code $ quote $ let
                articles $ {} $ |a
                  {} (:title |Title) (:custom false)
                    :paragraphs $ [] |text
                summaries $ assert-type (twig-articles articles)
                  Map String $ Map Tag Dynamic
              assert=
                {} $ |a $ {} (:title |Title) (:custom false)
                , summaries
            :tags $ #{} :unit
        'twig-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-container (db session records)
            let
                records-list $ decode-map-as records $ List Dynamic
                db-map $ decode-map-as db $ Map Tag Dynamic
                session-map $ decode-map-as
                  .unwrap-or session $ {}
                  Map Tag Dynamic
                user-id $ optional-field session-map :user-id
                router $ decode-map-as (required-field session-map :router) (Map Tag Dynamic)
                base-data $ {}
                  :logged-in? $ .some? user-id
                  :session session-map
                  :reel-length $ count records-list
                sessions $ decode-map-as (required-field db-map :sessions)
                  Map Number $ Map Tag Dynamic
                users $ decode-map-as (required-field db-map :users)
                  Map String $ Map Tag Dynamic
              merge base-data $ decode-map-as
                match user-id
                  (:some logged-in-id)
                    {}
                      :user $ twig-user $ match (try-decode-map-as logged-in-id String)
                        (:ok id)
                          .unwrap-or (get users id) ({})
                        (:err _) ({})
                      :router $ assoc router :data $ match (get router :name)
                        (:some route-name)
                          match route-name
                            :home $ {}
                              :articles $ twig-articles $ required-field db-map :articles
                              :focuses $ twig-focuses :article-id sessions users
                            :article $ let
                                article-id $ optional-field session-map :article-id
                              {}
                                :article $ match article-id
                                  (:some id)
                                    match (get db-map :articles)
                                      (:some articles-raw)
                                        .unwrap-or
                                          get
                                            decode-map-as articles-raw $ Map String Dynamic
                                            decode-map-as id String
                                          {}
                                      (:none) ({})
                                  (:none) ({})
                                :paragraph-id $ paragraph-id-to-wire session-map
                                :focuses $ twig-focuses :paragraph-id sessions users
                                :members $ twig-members article-id sessions users
                            :profile $ twig-profile sessions users
                            _ $ {}
                        (:none) ({})
                      :count $ count sessions
                      :color $ rand-hex-color!
                  (:none) ({})
                Map Tag Dynamic
          :examples $ []
          :schema $ quote $ Fn Dynamic (Option Dynamic) Dynamic
            -> $ Map Tag Dynamic
            :open :decode
          :tests $ []
            %{} 'TestEntry
              :name |guest-projection-retains-session-and-record-count
              :code $ quote $ let
                  session-value $ {} (:user-id None)
                    :router $ {} $ :name :home
                    :guest-field |preserved
                  db $ {}
                    :sessions $ {} $ 7 session-value
                    :users $ {}
                  projection $ twig-container db (Some session-value) ([] |record-a |record-b)
                assert= (Some false) (get projection :logged-in?)
                assert= (Some 2) (get projection :reel-length)
                assert= (Some session-value) (get projection :session)
                assert= None $ get projection :color
                assert= None $ get projection :count
              :tags $ #{} :business :unit
            %{} 'TestEntry (:name |rejects-non-list-records-before-db-access)
              :code $ quote $ assert= true
                try
                  do
                    twig-container None None $ {}
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
              :tags $ #{} :business :unit
        'twig-focuses $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-focuses (router-id sessions users)
            let
                sessions-map $ decode-map-as sessions $ Map Number (Map Tag Dynamic)
                users-map $ decode-map-as users $ Map String (Map Tag Dynamic)
                filtered $ decode-map-as
                  filter-kv sessions-map $ fn (k session)
                    let
                        session-map $ decode-map-as session $ Map Tag Dynamic
                        router-map $ decode-map-as (required-field session-map :router) (Map Tag Dynamic)
                      and (field-is? router-map :name :article)
                        .some? $ optional-field session-map :user-id
                        .some? $ optional-field session-map router-id
                  Map Number $ Map Tag Dynamic
                result $ -> filtered (map-entries)
                  map $ fn (entry)
                    hint-fn $ Fn
                      MapEntry Number $ Map Tag Dynamic
                      -> $ Map Tag Dynamic
                    let
                        k $ :key entry
                        session-map $ :value entry
                        article-id $ required-field session-map router-id
                        user-id $ decode-map-as (required-field session-map :user-id) 'String
                      {} (:id article-id)
                        :name $ match (get users-map user-id)
                          (:none) None
                          (:some user-map)
                            .unwrap-or (get user-map :name) None
                        :sid k
                  group-by $ fn (x)
                    hint-fn $ Fn (Map Tag Dynamic) (-> String)
                    decode-map-as (required-field x :id) 'String
              , result
          :examples $ []
          :schema $ quote $ Fn Tag
            Map Number $ Map Tag Dynamic
            Map String $ Map Tag Dynamic
            -> $ Map String $ List (Map Tag Dynamic)
            :open :decode
        'twig-members $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-members (article-id sessions users)
            let
                sessions-map $ decode-map-as sessions $ Map Number (Map Tag Dynamic)
                users-map $ decode-map-as users $ Map String (Map Tag Dynamic)
              let
                  filtered $ decode-map-as
                    filter-kv sessions-map $ fn (k session)
                      let
                          session-map $ decode-map-as session $ Map Tag Dynamic
                          router $ decode-map-as (required-field session-map :router) (Map Tag Dynamic)
                        and (field-is? router :name :article)
                          = article-id $ optional-field session-map :article-id
                    Map Number $ Map Tag Dynamic
                filter-map-kv filtered $ fn (k session)
                  let
                      session-map $ decode-map-as session $ Map Tag Dynamic
                    MapEntryDecision :keep k $ user-name-to-wire $ read-session-user-name users-map session-map
          :examples $ []
          :schema $ quote $ Fn (Option Dynamic)
            Map Number $ Map Tag Dynamic
            Map String $ Map Tag Dynamic
            -> $ Map Number app.schema/WireData
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |member-and-profile-keep-session-keys)
            :code $ quote $ let
                sessions $ {}
                  7 $ {} (:user-id |u-1) (:article-id |a-1)
                    :router $ {} $ :name :article
                  8 $ {} (:user-id |u-2) (:article-id |a-2)
                    :router $ {} $ :name :article
                users $ {}
                  |u-1 $ {} $ :name "|Ada🐈"
                  |u-2 $ {} $ :name |Bob
                members $ twig-members (Some |a-1) sessions users
                profiles $ twig-profile sessions users
              assert= (Some "|Ada🐈") (get members 7)
              assert= true $ .none? $ get members 8
              assert= (Some |Bob) (get profiles 8)
            :tags $ #{} :business :unit
        'twig-profile $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-profile (sessions users)
            let
                sessions-map $ decode-map-as sessions $ Map Number (Map Tag Dynamic)
                users-map $ decode-map-as users $ Map String (Map Tag Dynamic)
                filtered $ decode-map-as
                  filter-kv sessions-map $ fn (k session)
                    .some? $ optional-field
                      decode-map-as session $ Map Tag Dynamic
                      , :user-id
                  Map Number $ Map Tag Dynamic
              filter-map-kv filtered $ fn (k session)
                let
                    session-map $ decode-map-as session $ Map Tag Dynamic
                  MapEntryDecision :keep k $ user-name-to-wire $ read-session-user-name users-map session-map
          :examples $ []
          :schema $ quote $ Fn
            Map Number $ Map Tag Dynamic
            Map String $ Map Tag Dynamic
            -> $ Map Number app.schema/WireData
            :open :decode
        'user-name-to-wire $ %{} 'CodeEntry
          :doc "|Wire encoder for member/profile maps: the client renders a nil name as an empty span."
          :code $ quote $ defn user-name-to-wire (user-name)
            match user-name
              (:some value) value
              (:none) None
          :examples $ []
          :schema $ quote $ Fn (Option String) (-> app.schema/WireData)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.container
          :require
            app.decode :refer $ required-field optional-field field-is?
            app.twig.user :refer $ twig-user
            calcit.std.rand :refer $ rand-hex-color!
            app.util :refer $ filter-kv
    'app.twig.user $ %{} 'FileEntry
      :defs $ {} $ 'twig-user
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-user (user) (dissoc user :password)
          :examples $ []
          :schema $ quote $ Fn (Map Tag V)
            -> $ Map Tag V
            :generics V
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.user
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (db op sid op-id op-time)
            decode-map-as
              match op
                (:session/connect _) (session/connect db sid)
                (:session/disconnect _) (session/disconnect db sid)
                (:session/remove-message op-data)
                  session/remove-message db
                    app.decode/read-message-id $ decode-map-as op-data $ Map Tag Dynamic
                    , sid
                (:user/log-in op-data)
                  user/log-in db (user/read-login-credentials op-data) sid op-id op-time
                (:user/sign-up op-data)
                  user/sign-up db (user/read-login-credentials op-data) sid op-id op-time
                (:user/log-out _) (user/log-out db sid)
                (:session/view-article op-data)
                  session/view-article db (decode-map-as op-data 'String) sid
                (:router/change op-data) (router/change db op-data sid op-id op-time)
                (:paragraph/prepend _) (paragraph/para-prepend db sid op-id op-time)
                (:paragraph/append-to op-data)
                  paragraph/append-to db (decode-map-as op-data 'String) sid op-id op-time
                (:paragraph/content op-data)
                  let
                      fields $ decode-map-as op-data $ Map Tag Dynamic
                      id $ decode-map-as (app.decode/required-field fields :id) 'String
                      time $ decode-map-as (app.decode/required-field fields :time) 'Number
                      text $ decode-map-as (app.decode/required-field fields :text) 'String
                      edit $ schema/ParagraphContent :id id :time time :text text
                    paragraph/update-content db edit sid op-id op-time
                (:paragraph/remove op-data)
                  paragraph/remove-one db (decode-map-as op-data 'String) sid op-id op-time
                (:paragraph/move op-data)
                  paragraph/move db (paragraph/read-move-keys op-data) sid
                (:paragraph/edit op-data)
                  paragraph/edit db (decode-map-as op-data 'String) sid op-id op-time
                (:paragraph/finish-editing _) (paragraph/finish-editing db sid)
                (:article/create op-data)
                  article/create db (decode-map-as op-data 'String) sid op-id op-time
                (:article/remove-one op-data)
                  article/remove-one db (decode-map-as op-data 'String) sid op-id op-time
                (:article/title op-data)
                  let
                      fields $ decode-map-as op-data $ Map Tag Dynamic
                      id $ decode-map-as (app.decode/required-field fields :id) 'String
                      title $ decode-map-as (app.decode/required-field fields :title) 'String
                      edit $ schema/ArticleTitle :id id :title title
                    article/change-title db edit sid op-id op-time
                _ $ do (println "|Unknown op:" op) db
              Map Tag Dynamic
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) Operation Number String Number
            -> $ Map Tag Dynamic
            :generics Operation
            :features :io
            :open :decode
          :tests $ []
            %{} 'TestEntry
              :name |session-operation-preserves-root-and-numeric-key
              :code $ quote $ let
                  db $ {}
                    :sessions $ {}
                    :users $ {} $ |u-1
                      {} $ :name |Ada
                  connected $ updater db (schema/ServerOp :session/connect None) 42 |op-1 1
                  sessions $ decode-map-as
                    .unwrap-or (get connected :sessions) ({})
                    Map Number Dynamic
                  session-value $ decode-map-as
                    .unwrap-or (get sessions 42) ({})
                    Map Tag Dynamic
                assert= (Some 42) (get session-value :id)
                assert= (get db :users) (get connected :users)
                assert= db $ updater connected (schema/ServerOp :session/disconnect None) 42 |op-2 2
              :tags $ #{} :unit :updater
            %{} 'TestEntry (:name |legacy-edit-maps-update-article-and-paragraph)
              :code $ quote $ let
                  db $ {}
                    :sessions $ {} $ 42
                      {} $ :article-id |a
                    :articles $ {} $ |a
                      {} (:title |before)
                        :paragraphs $ {} $ |p
                          {} $ :content |before
                  titled $ updater db
                    schema/ServerOp :article/title $ {} (:id |a) (:title "|标题🐈")
                    , 42 |title 1
                  edited $ updater titled
                    schema/ServerOp :paragraph/content $ {} (:id |p) (:time 2) (:text "|正文🌱")
                    , 42 |edit 2
                  articles $ decode-map-as
                    .unwrap-or (get edited :articles) ({})
                    Map String Dynamic
                  article $ decode-map-as
                    .unwrap-or (get articles |a) ({})
                    Map Tag Dynamic
                  paras $ app.decode/read-article-paragraphs edited |a
                  para $ .unwrap-or (get paras |p) ({})
                assert= (Some "|标题🐈") (get article :title)
                assert= (Some "|正文🌱") (get para :content)
                assert= (Some 2) (get para :time)
              :tags $ #{} :unit :updater
            %{} 'TestEntry (:name |unknown-operation-preserves-root-map)
              :code $ quote $ let
                  db $ {}
                    :sessions $ {} $ 42
                      {} $ :id 42
                    :users $ {}
                assert= db $ updater db (schema/ServerOp :unknown None) 42 |op 1
              :tags $ #{} :unit :updater
            %{} 'TestEntry
              :name |removal-preserves-numeric-session-and-other-messages
              :code $ quote $ let
                  removed-message $ {} (:id |m-1) (:text "|错误🐈")
                  second $ {} (:id |m-2) (:text "|保留")
                  other-session $ {} $ :messages
                    {} $ |m-3 second
                  current-session $ {}
                    :cursor $ [] :article 42
                    :messages $ {} (|m-1 removed-message) (|m-2 second)
                  db $ {}
                    :users $ {} $ |u-1
                      {} $ :name |Ada
                    :sessions $ {} (42 current-session) (7 other-session)
                  expected $ app.decode/update-session db 42 $ fn (session)
                    assoc session :messages $ {} $ |m-2 second
                assert= expected $ updater db
                  schema/ServerOp :session/remove-message $ {} (:id |m-1) (:index 1) (:time 3)
                  , 42 |op 1
              :tags $ #{} :message :unit
            %{} 'TestEntry (:name |removal-rejects-invalid-payload-and-message-key)
              :code $ quote $ let
                  rejected? $ fn (payload)
                    hint-fn $ Fn Dynamic $ -> Bool
                    try
                      do
                        updater ({}) (schema/ServerOp :session/remove-message payload) 42 |op 1
                        , false
                      fn (message)
                        hint-fn $ Fn String $ -> Bool
                        , true
                assert= true $ rejected? None
                assert= true $ rejected? $ {}
                assert= true $ rejected? $ {} (:id 42)
                assert= true $ rejected? $ {} (:id None)
              :tags $ #{} :message :unit
            %{} 'TestEntry
              :name |move-preserves-content-and-updates-numeric-session-cursor
              :code $ quote $ let
                  original $ {}
                    :sessions $ {} $ 7
                      {} (:article-id |article) (:paragraph-id |b)
                    :articles $ {} $ |article
                      {} $ :paragraphs $ {}
                        |a $ {} (:content |first) (:time 0)
                        |b $ {} (:content |second) (:time 0)
                  next-db $ updater original
                    schema/ServerOp :paragraph/move $ {} (:target |b) (:base |a)
                    , 7 |move-op 1
                  paragraphs $ app.decode/read-article-paragraphs next-db |article
                  cursor $ decode-map-as
                    .unwrap-or (app.decode/read-session-field next-db 7 :paragraph-id) |
                    , 'String
                  rejected? $ fn (payload)
                    try
                      do
                        updater original (schema/ServerOp :paragraph/move payload) 7 |move-op 1
                        , false
                      fn (message) true
                assert= 2 $ paragraphs.len
                assert= false $ paragraphs.contains-key? |b
                assert= (Some |second)
                  get
                    .unwrap-or (get paragraphs cursor) ({})
                    , :content
                assert= (Some |first)
                  get
                    .unwrap-or (get paragraphs |a) ({})
                    , :content
                assert= true $ rejected? $ {} (:base |a)
                assert= true $ rejected? $ {} (:target |b)
              :tags $ #{} :business :unit
            %{} 'TestEntry (:name |rejects-non-string-key-before-db-access)
              :code $ quote $ assert= true
                try
                  do
                    updater ({}) (schema/ServerOp :paragraph/append-to 9) 7 |new-id 42
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
              :tags $ #{} :text-boundary :unit
            %{} 'TestEntry
              :name |preserves-existing-paragraph-and-updates-numeric-session-cursor
              :code $ quote $ let
                  base-key bisection-key.core/mid-id
                  original $ {} (:id |existing-id) (:time 1) (:content "|原文🌱")
                  db $ {}
                    :sessions $ {} $ 7
                      {} (:article-id |a) (:paragraph-id base-key)
                    :users $ {}
                    :articles $ {} $ |a
                      {} $ :paragraphs $ {} (base-key original)
                  next-db $ updater db (schema/ServerOp :paragraph/append-to base-key) 7 |new-id 42
                  new-key $ decode-map-as
                    .unwrap-or (app.decode/read-session-field next-db 7 :paragraph-id) |
                    , 'String
                  paragraphs-map $ app.decode/read-article-paragraphs next-db |a
                  orig-paragraphs $ app.decode/read-article-paragraphs db |a
                assert= 2 $ count paragraphs-map
                assert= (Some original) (get paragraphs-map base-key)
                assert= false $ = base-key new-key
                assert=
                  Some $ {} (:id |new-id) (:time 42) (:content |)
                  get paragraphs-map new-key
                assert= (Some original) (get orig-paragraphs base-key)
              :tags $ #{} :business :unit
            %{} 'TestEntry (:name |article-create-requires-text)
              :code $ quote $ let
                  db $ {}
                    :sessions $ {}
                    :articles $ {}
                  updated $ updater db (schema/ServerOp :article/create "|标题🌱") 7 |a-1 1
                  articles $ decode-map-as
                    .unwrap-or (get updated :articles) ({})
                    Map String Dynamic
                  article $ decode-map-as
                    .unwrap-or (get articles |a-1) ({})
                    Map Tag Dynamic
                assert= (Some "|标题🌱") (get article :title)
                assert= true $ try
                  do
                    updater db (schema/ServerOp :article/create 9) 7 |a-2 2
                    , false
                  fn (message) true
              :tags $ #{} :business :unit
            %{} 'TestEntry (:name |rejects-non-string-record-ids)
              :code $ quote $ let
                  db $ {}
                    :sessions $ {}
                    :articles $ {}
                  rejected? $ fn (op)
                    try
                      do (updater db op 7 |operation 1) false
                      fn (message) true
                assert= true $ rejected? $ schema/ServerOp :article/remove-one 9
                assert= true $ rejected? $ schema/ServerOp :paragraph/remove 9
                assert= true $ rejected? $ schema/ServerOp :paragraph/edit 9
              :tags $ #{} :business :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require (app.updater.session :as session) (app.updater.user :as user) (app.updater.router :as router) (app.updater.paragraph :as paragraph) (app.updater.article :as article) (app.schema :as schema)
    'app.updater.article $ %{} 'FileEntry
      :defs $ {}
        'change-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn change-title (db edit sid op-id op-time)
            app.decode/update-article db (:id edit)
              fn (article)
                assoc article :title $ :title edit
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) schema/ArticleTitle Number String Number
            -> $ Map Tag Dynamic
            :open :decode
        'create $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn create (db op-data sid op-id op-time)
            app.decode/update-article db op-id $ fn (_article)
              merge schema/article $ {} (:id op-id) (:title op-data)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String Number String Number
            -> $ Map Tag Dynamic
            :open :decode
        'remove-one $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-one (db op-data sid op-id op-time)
            update db :articles $ fn (articles)
              dissoc
                decode-map-as articles $ Map String Dynamic
                , op-data
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String Number String Number
            -> $ Map Tag Dynamic
            :open :decode
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.article
          :require $ app.schema :as schema
    'app.updater.paragraph $ %{} 'FileEntry
      :defs $ {}
        'MoveKeys $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct MoveKeys (:target String) (:base String)
          :examples $ []
          :schema $ quote StructDef
        'append-to $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn append-to (db base-key sid op-id op-time)
            match (app.decode/read-session-field db sid :article-id)
              (:none) db
              (:some raw-article-id)
                let
                    article-id $ decode-map-as raw-article-id 'String
                    paragraphs $ app.decode/read-article-paragraphs db article-id
                    new-key $ bisection-util/key-after paragraphs base-key
                  -> db
                    app.decode/update-article-paragraphs article-id $ fn (paras)
                      assoc paras new-key $ merge schema/paragraph $ {} (:id op-id) (:time op-time)
                    app.decode/update-session sid $ fn (session) (assoc session :paragraph-id new-key)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String Number String Number
            -> $ Map Tag Dynamic
            :open :decode
        'edit $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edit (db op-data sid op-id op-time)
            let
                paragraph-id op-data
              match (app.decode/read-session-field db sid :article-id)
                (:none)
                  app.decode/update-session db sid $ fn (session) (assoc session :paragraph-id paragraph-id)
                (:some raw-article-id)
                  let
                      article-id $ decode-map-as raw-article-id 'String
                    -> db
                      app.decode/update-article-paragraphs article-id $ fn (paras)
                        let
                            para $ decode-map-as
                              .unwrap-or (get paras paragraph-id) ({})
                              Map Tag Dynamic
                          assoc paras paragraph-id $ assoc para :time op-time
                      app.decode/update-session sid $ fn (session) (assoc session :paragraph-id paragraph-id)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String Number String Number
            -> $ Map Tag Dynamic
            :open :decode
        'finish-editing $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn finish-editing (db sid)
            app.decode/update-session db sid $ fn (session) (assoc session :paragraph-id None)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) Number
            -> $ Map Tag Dynamic
            :open :decode
        'move $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn move (db move-keys sid)
            let
                target-key $ :target move-keys
                base-key $ :base move-keys
              match (app.decode/read-session-field db sid :article-id)
                (:none) db
                (:some raw-article-id)
                  let
                      article-id $ decode-map-as raw-article-id 'String
                      paragraphs $ app.decode/read-article-paragraphs db article-id
                    match (get paragraphs target-key)
                      (:none) db
                      (:some paragraph)
                        let
                            new-key $ if
                              > (&str:compare target-key base-key) 0
                              bisection-util/key-before paragraphs base-key
                              bisection-util/key-after paragraphs base-key
                          -> db
                            app.decode/update-article-paragraphs article-id $ fn (paras)
                              -> paras (assoc new-key paragraph) (dissoc target-key)
                            app.decode/update-session sid $ fn (session)
                              let
                                  old-key $ get session :paragraph-id
                                if (present? old-key) (assoc session :paragraph-id new-key) (assoc session :paragraph-id None)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) MoveKeys Number
            -> $ Map Tag Dynamic
            :open :decode
        'para-prepend $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn para-prepend (db sid op-id op-time)
            match (app.decode/read-session-field db sid :article-id)
              (:none) db
              (:some raw-article-id)
                let
                    article-id $ decode-map-as raw-article-id 'String
                    paragraphs $ app.decode/read-article-paragraphs db article-id
                    new-key $ bisection-util/key-prepend paragraphs
                  -> db
                    app.decode/update-article-paragraphs article-id $ fn (paras)
                      assoc paras new-key $ merge schema/paragraph $ {} (:id op-id) (:time op-time)
                    app.decode/update-session sid $ fn (session) (assoc session :paragraph-id new-key)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) Number String Number
            -> $ Map Tag Dynamic
            :open :decode
        'read-move-keys $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-move-keys (raw)
            let
                fields $ decode-map-as raw $ Map Tag String
                target-key $ match (get fields :target)
                  (:some value) value
                  (:none) (raise "|paragraph move requires :target")
                base-key $ match (get fields :base)
                  (:some value) value
                  (:none) (raise "|paragraph move requires :base")
              MoveKeys :target target-key :base base-key
          :examples $ []
          :schema $ quote $ Fn Input (-> MoveKeys) (:generics Input)
        'remove-one $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-one (db op-data sid op-id op-time)
            match (app.decode/read-session-field db sid :article-id)
              (:none)
                app.decode/update-session db sid $ fn (session) (assoc session :paragraph-id None)
              (:some raw-article-id)
                let
                    article-id $ decode-map-as raw-article-id 'String
                  -> db
                    app.decode/update-article-paragraphs article-id $ fn (paras) (dissoc paras op-data)
                    app.decode/update-session sid $ fn (session) (assoc session :paragraph-id None)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String Number String Number
            -> $ Map Tag Dynamic
            :open :decode
          :tests $ []
            %{} 'TestEntry
              :name |removes-only-selected-paragraph-and-clears-numeric-session-cursor
              :code $ quote $ let
                  db $ {}
                    :sessions $ {} $ 7
                      {} (:article-id |a) (:paragraph-id |T)
                    :articles $ {} $ |a
                      {} $ :paragraphs $ {}
                        |T $ {} $ :content "|删除对象"
                        |g $ {} $ :content "|保留对象🌱"
                  next-db $ remove-one db |T 7 |operation-id 42
                  next-sessions $ decode-map-as
                    .unwrap-or (get next-db :sessions) ({})
                    Map Number Dynamic
                  next-session $ decode-map-as
                    .unwrap-or (get next-sessions 7) ({})
                    Map Tag Dynamic
                  prev-paras $ app.decode/read-article-paragraphs db |a
                  next-paras $ app.decode/read-article-paragraphs next-db |a
                assert= (Some None) (get next-session :paragraph-id)
                assert= (get prev-paras |g) (get next-paras |g)
                assert= (Some |T) (app.decode/read-session-field db 7 :paragraph-id)
                assert= None $ get next-paras |T
                assert= true $ contains? next-session :paragraph-id
              :tags $ #{} :business :unit
            %{} 'TestEntry
              :name |missing-paragraph-keeps-content-and-clears-cursor
              :code $ quote $ let
                  db $ {}
                    :sessions $ {} $ 7
                      {} (:article-id |a) (:paragraph-id |T)
                    :articles $ {} $ |a
                      {} $ :paragraphs $ {}
                        |T $ {} $ :content "|删除对象"
                        |g $ {} $ :content "|保留对象🌱"
                  next-db $ remove-one db |absent 7 |operation-id 42
                  next-sessions $ decode-map-as
                    .unwrap-or (get next-db :sessions) ({})
                    Map Number Dynamic
                  next-session $ decode-map-as
                    .unwrap-or (get next-sessions 7) ({})
                    Map Tag Dynamic
                  prev-paras $ app.decode/read-article-paragraphs db |a
                  next-paras $ app.decode/read-article-paragraphs next-db |a
                assert= (Some None) (get next-session :paragraph-id)
                assert= (get prev-paras |g) (get next-paras |g)
                assert= (Some |T) (app.decode/read-session-field db 7 :paragraph-id)
                assert= prev-paras next-paras
                assert= true $ contains? next-session :paragraph-id
              :tags $ #{} :business :unit
        'update-content $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn update-content (db edit sid op-id op-time)
            match (app.decode/read-session-field db sid :article-id)
              (:none) db
              (:some raw-article-id)
                let
                    article-id $ decode-map-as raw-article-id 'String
                    para-id $ :id edit
                  app.decode/update-article-paragraphs db article-id $ fn (paras)
                    let
                        para $ decode-map-as
                          .unwrap-or (get paras para-id) ({})
                          Map Tag Dynamic
                      assoc paras para-id $ -> para
                        assoc :time $ :time edit
                        assoc :content $ :text edit
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) schema/ParagraphContent Number String Number
            -> $ Map Tag Dynamic
            :open :decode
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.paragraph
          :require (bisection-key.util :as bisection-util) (app.schema :as schema)
            app.decode :refer $ required-field present?
    'app.updater.router $ %{} 'FileEntry
      :defs $ {} $ 'change
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn change (db op-data session-id op-id op-time)
            app.decode/update-session db session-id $ fn (session) (assoc session :router op-data)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) Dynamic Number String Number
            -> $ Map Tag Dynamic
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |preserves-open-route-data)
            :code $ quote $ let
                db $ {} $ :sessions
                  {} $ 7 $ {}
                    :router $ {} $ :name :home
                route $ {} (:name :article) (:title "|旧标题🐈")
                  :data $ {} (:id |a-1) (:count 2)
                  :router None
                next-db $ change db route 7 |op 1
              assert= (Some route) (app.decode/read-session-field next-db 7 :router)
              assert= (Some :home)
                match (app.decode/read-session-field db 7 :router)
                  (:some r)
                    get
                      decode-map-as r $ Map Tag Dynamic
                      , :name
                  (:none) None
            :tags $ #{} :legacy :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.router
    'app.updater.session $ %{} 'FileEntry
      :defs $ {}
        'connect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect (db session-id)
            app.decode/update-session db session-id $ fn (_session)
              merge schema/session $ {} $ :id session-id
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) Number
            -> $ Map Tag Dynamic
            :open :decode
        'disconnect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn disconnect (db session-id)
            update db :sessions $ fn (sessions)
              dissoc
                decode-map-as sessions $ Map Number Dynamic
                , session-id
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) Number
            -> $ Map Tag Dynamic
            :open :decode
        'remove-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-message (db message-id sid)
            app.decode/update-session db sid $ fn (session)
              let
                  messages $ decode-map-as
                    .unwrap-or (get session :messages) ({})
                    Map String Dynamic
                assoc session :messages $ dissoc messages message-id
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String Number
            -> $ Map Tag Dynamic
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |missing-message-preserves-existing-data)
            :code $ quote $ let
                message $ {} (:id |m-1) (:text "|保留")
                db $ {} $ :sessions
                  {} $ 42 $ {}
                    :messages $ {} $ |m-1 message
              assert= db $ remove-message db |missing 42
              assert=
                {} $ :sessions $ {}
                  42 $ {} $ :messages ({})
                remove-message ({}) |missing 42
            :tags $ #{} :message :unit
        'view-article $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn view-article (db article-id sid)
            app.decode/update-session db sid $ fn (session)
              -> session (assoc :article-id article-id) (assoc :paragraph-id None)
                assoc :router $ {} $ :name :article
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String Number
            -> $ Map Tag Dynamic
            :open :decode
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.session
          :require $ app.schema :as schema
    'app.updater.user $ %{} 'FileEntry
      :defs $ {}
        'LoginCredentials $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct LoginCredentials (:username String) (:password String)
          :examples $ []
          :schema $ quote StructDef
        'log-in $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-in (db credentials sid op-id op-time)
            let
                db-map $ decode-map-as db $ Map Tag Dynamic
                username $ :username credentials
                password $ :password credentials
                users $ decode-map-as
                  .unwrap-or (get db-map :users) ({})
                  Map String $ Map Tag Dynamic
                maybe-user $ -> users (distinct-values) (.to-list)
                  find $ fn (user)
                    field-is?
                      decode-map-as user $ Map Tag Dynamic
                      , :name username
              app.decode/update-session db-map sid $ fn (session-map)
                if (maybe-user .some?)
                  let
                      user-map $ decode-map-as (.unwrap maybe-user) (Map Tag Dynamic)
                    if
                      field-is? user-map :password $ md5 password
                      assoc session-map :user-id $ required-field user-map :id
                      update session-map :messages $ fn (messages)
                        assoc
                          decode-map-as messages $ Map String Dynamic
                          , op-id $ {} (:id op-id)
                            :text $ str "|Wrong password for " username
                  update session-map :messages $ fn (messages)
                    assoc
                      decode-map-as messages $ Map String Dynamic
                      , op-id $ {} (:id op-id)
                        :text $ str "|No user named: " username
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) LoginCredentials Number String Number
            -> $ Map Tag Dynamic
            :open :decode
        'log-out $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-out (db session-id)
            app.decode/update-session db session-id $ fn (session) (assoc session :user-id None)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) Number
            -> $ Map Tag Dynamic
            :open :decode
        'read-login-credentials $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-login-credentials (value)
            let
                fields $ decode-map-as value $ List Dynamic
                username $ decode-map-as (&list:nth fields 0) 'String
                password $ decode-map-as (&list:nth fields 1) 'String
              LoginCredentials :username username :password password
          :examples $ []
          :schema $ quote $ Fn Input (-> LoginCredentials) (:generics Input)
          :tests $ []
            %{} 'TestEntry (:name |credentials-strings-and-extra-fields)
              :code $ quote $ let
                  source $ [] "|用户🐈" |password 42
                  value $ read-login-credentials source
                assert= "|用户🐈" $ :username value
                assert= |password $ :password value
                assert= 42 $ &list:nth source 2
              :tags $ #{} :input-boundary :unit
            %{} 'TestEntry (:name |credentials-empty-password-preserved)
              :code $ quote $ let
                  value $ read-login-credentials $ [] |guest |
                assert= |guest $ :username value
                assert= | $ :password value
              :tags $ #{} :input-boundary :unit
            %{} 'TestEntry (:name |credentials-reject-invalid-fields)
              :code $ quote $ let
                  rejected? $ fn (value)
                    hint-fn $ Fn Dynamic $ -> Bool
                    try
                      do (read-login-credentials value) false
                      fn (message)
                        hint-fn $ Fn String $ -> Bool
                        , true
                assert= true $ rejected? $ [] 42 |password
                assert= true $ rejected? $ [] |user None
                assert= true $ rejected? $ [] |user
                assert= true $ rejected? $ {}
                assert= true $ rejected? None
              :tags $ #{} :input-boundary :unit
        'sign-up $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sign-up (db credentials sid op-id op-time)
            let
                db-map $ decode-map-as db $ Map Tag Dynamic
                username $ :username credentials
                password $ :password credentials
                users $ decode-map-as
                  .unwrap-or (get db-map :users) ({})
                  Map String $ Map Tag Dynamic
                maybe-user $ find
                  .to-list $ distinct-values users
                  fn (user)
                    field-is?
                      decode-map-as user $ Map Tag Dynamic
                      , :name username
              if (maybe-user .some?)
                app.decode/update-session db-map sid $ fn (session)
                  let
                      messages $ decode-map-as
                        .unwrap-or (get session :messages) ({})
                        Map String Dynamic
                    assoc session :messages $ assoc messages op-id $ {} (:id op-id)
                      :text $ str "|Name is taken: " username
                let
                    db-with-session $ app.decode/update-session db-map sid $ fn (session) (assoc session :user-id op-id)
                    next-users $ assoc users op-id $ {} (:id op-id) (:name username) (:nickname username)
                      :password $ md5 password
                      :avatar None
                  assoc db-with-session :users next-users
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) LoginCredentials Number String Number
            -> $ Map Tag Dynamic
            :open :decode
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.user
          :require
            calcit.std.hash :refer $ md5
            app.decode :refer $ required-field field-is?
    'app.util $ %{} 'FileEntry
      :defs $ {}
        'delay-focus! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn delay-focus! (duration target)
            set-timeout!
              fn ()
                let
                    el $ query-selector target
                  if (el .some?)
                    .focus! $ el .unwrap
                    js/console.warn "|focus target box not ready."
                , &unit
              , duration
            , &unit
          :examples $ []
          :schema $ quote $ Fn Number String (-> Unit) (:features :js-ffi)
        'filter-kv $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn filter-kv (xs f)
            filter-map-kv xs $ fn (k v)
              if (f k v) (MapEntryDecision :keep k v) (MapEntryDecision :drop)
          :examples $ []
          :schema $ quote $ Fn (Map K V)
            Fn K V $ -> Bool
            -> $ Map K V
            :generics K V
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.util
          :require $ js-ffi.browser :refer $ query-selector set-timeout!
    'app.wasi-host $ %{} 'FileEntry
      :defs $ {}
        '*ctrl-c-task $ %{} 'CodeEntry (:doc "|Signal listener task handle.")
          :code $ quote $ defref *ctrl-c-task
            assert-type None $ Option FfiTask
          :examples $ []
          :schema $ quote $ Ref (Option FfiTask)
        '*host-task $ %{} 'CodeEntry (:doc "|Running WASI realtime host task handle.")
          :code $ quote $ defref *host-task
            assert-type None $ Option FfiTask
          :examples $ []
          :schema $ quote $ Ref (Option FfiTask)
        'env-port $ %{} 'CodeEntry
          :doc "|Read TCP listen port from PORT or port environment variables."
          :code $ quote $ defn env-port (default-port)
            let
                raw $ match (get-env |PORT)
                  (:some v) v
                  (:none)
                    .unwrap-or (get-env |port) |
              if (empty? raw) default-port $ result:unwrap-or (parse-float raw) default-port
          :examples $ []
          :schema $ quote $ Fn Number (-> Number) (:features :io)
        'env-str $ %{} 'CodeEntry (:doc "|Read environment variable string with fallback.")
          :code $ quote $ defn env-str (k fallback)
            match (get-env k)
              (:some v)
                if (empty? v) fallback v
              (:none) fallback
          :examples $ []
          :schema $ quote $ Fn String String (-> String) (:features :io)
        'main! $ %{} 'CodeEntry
          :doc "|Start Tabletwo WASI realtime component server via calcit-wss."
          :code $ quote $ defn main! ()
            let
                component-path $ env-str |TABLETWO_COMPONENT |.calcit/wasi-out/program.wasm
                storage-path $ env-str |TABLETWO_STORAGE |storage.cirru
                host $ env-str |HOST |127.0.0.1
                port $ env-port 11003
                cfg $ RealtimeHostConfig :component-path component-path :storage-path (Some storage-path) :host host :port port :max-memory-bytes 16777216
                task $ wss-serve-realtime-component! cfg $ fn (event)
                  match event
                    (:listening ws-url health-url) (println "|Tabletwo WASI host listening on" ws-url health-url |storage: storage-path)
                    (:snapshot-saved count) (println "|Tabletwo snapshot saved:" count)
                    (:error msg)
                      do
                        match (deref *ctrl-c-task)
                          (:some ct) (.cancel-with! ct :host-error)
                          (:none) &unit
                        raise msg
                ctrl-task $ on-ctrl-c! on-exit!
              reset! *host-task $ Some task
              reset! *ctrl-c-task $ Some ctrl-task
              , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'on-exit! $ %{} 'CodeEntry (:doc "|Gracefully cancel WASI host on Ctrl-C.")
          :code $ quote $ defn on-exit! ()
            match @*host-task
              (:some t) (.cancel-with! t :sigint)
              (:none) &unit
            reset! *host-task None
            reset! *ctrl-c-task None
            println "|Tabletwo WASI host exited."
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc "|Reload hook stub.")
          :code $ quote $ defn reload! () &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.wasi-host
          :require
            calcit.std.process :refer $ on-ctrl-c!
            wss.wasi :refer $ wss-serve-realtime-component! RealtimeHostConfig
    'app.wasi-model $ %{} 'FileEntry
      :defs $ {}
        'ApplyOutcome $ %{} 'CodeEntry
          :doc "|Pure state transition outcome plus dirty persistence flag."
          :code $ quote $ defstruct ApplyOutcome (:db app.wasi-model/TabletwoDb) (:dirty Bool)
          :examples $ []
          :schema $ quote StructDef
        'ArticleRecord $ %{} 'CodeEntry (:doc "|Closed article entity stored in TabletwoDb.")
          :code $ quote $ defstruct ArticleRecord (:id String) (:title String)
            :paragraphs $ Map String app.wasi-model/ParagraphRecord
          :examples $ []
          :schema $ quote StructDef
        'ArticleTitleEdit $ %{} 'CodeEntry (:doc "|Closed payload for :article/title.")
          :code $ quote $ defstruct ArticleTitleEdit (:id String) (:title String)
          :examples $ []
          :schema $ quote StructDef
        'MoveKeys $ %{} 'CodeEntry (:doc "|Closed payload for :paragraph/move.")
          :code $ quote $ defstruct MoveKeys (:target String) (:base String)
          :examples $ []
          :schema $ quote StructDef
        'ParagraphContentEdit $ %{} 'CodeEntry (:doc "|Closed payload for :paragraph/content.")
          :code $ quote $ defstruct ParagraphContentEdit (:id String) (:time Number) (:text String)
          :examples $ []
          :schema $ quote StructDef
        'ParagraphRecord $ %{} 'CodeEntry
          :doc "|Closed paragraph entity stored in ArticleRecord."
          :code $ quote $ defstruct ParagraphRecord (:id String) (:content String) (:time Number)
          :examples $ []
          :schema $ quote StructDef
        'TabletwoDb $ %{} 'CodeEntry (:doc "|Closed root Tabletwo database state.")
          :code $ quote $ defstruct TabletwoDb
            :sessions $ Map Number app.wasi-model/TabletwoSession
            :users $ Map String cumulo-reel.realtime/UserRecord
            :articles $ Map String app.wasi-model/ArticleRecord
          :examples $ []
          :schema $ quote StructDef
        'TabletwoSession $ %{} 'CodeEntry (:doc "|Closed Tabletwo WebSocket session record.")
          :code $ quote $ defstruct TabletwoSession (:id Number)
            :user-id $ Option String
            :nickname $ Option String
            :router cumulo-reel.realtime/RouterState
            :messages $ Map String cumulo-reel.realtime/MessageRecord
            :article-id $ Option String
            :paragraph-id $ Option String
          :examples $ []
          :schema $ quote StructDef
        'WireOp $ %{} 'CodeEntry
          :doc "|Closed client wire operation matching Tabletwo protocol."
          :code $ quote $ defenum WireOp (:session/remove-message String) (:session/view-article String) (:user/log-in cumulo-reel.realtime/CredentialsPair) (:user/sign-up cumulo-reel.realtime/CredentialsPair) (:user/log-out) (:router/change cumulo-reel.realtime/RouterState) (:paragraph/prepend) (:paragraph/append-to String) (:paragraph/content app.wasi-model/ParagraphContentEdit) (:paragraph/remove String) (:paragraph/move app.wasi-model/MoveKeys) (:paragraph/edit String) (:paragraph/finish-editing) (:article/create String) (:article/remove-one String) (:article/title app.wasi-model/ArticleTitleEdit)
          :examples $ []
          :schema $ quote EnumDef
        'add-session-msg $ %{} 'CodeEntry
          :doc "|Attach feedback MessageRecord to a TabletwoSession."
          :code $ quote $ defn add-session-msg (sess op-id text)
            let
                msgs $ assoc (:messages sess) op-id $ cr/MessageRecord :id op-id :text text
              TabletwoSession :id (:id sess) :user-id (:user-id sess) :nickname (:nickname sess) :router (:router sess) :messages msgs :article-id (:article-id sess) :paragraph-id $ :paragraph-id sess
          :examples $ []
          :schema $ quote $ Fn TabletwoSession String String (-> TabletwoSession)
        'apply-article-create $ %{} 'CodeEntry (:doc "|Create a new empty article in TabletwoDb.")
          :code $ quote $ defn apply-article-create (db title op-id)
            let
                new-article $ ArticleRecord :id op-id :title title :paragraphs $ {}
                next-db $ TabletwoDb :sessions (:sessions db) :users (:users db) :articles $ assoc (:articles db) op-id new-article
              ApplyOutcome :db next-db :dirty true
          :examples $ []
          :schema $ quote $ Fn TabletwoDb String String (-> ApplyOutcome)
        'apply-article-remove $ %{} 'CodeEntry (:doc "|Delete an article by id from TabletwoDb.")
          :code $ quote $ defn apply-article-remove (db aid)
            let
                next-db $ TabletwoDb :sessions (:sessions db) :users (:users db) :articles $ dissoc (:articles db) aid
              ApplyOutcome :db next-db :dirty true
          :examples $ []
          :schema $ quote $ Fn TabletwoDb String (-> ApplyOutcome)
        'apply-article-title $ %{} 'CodeEntry (:doc "|Rename an existing article.")
          :code $ quote $ defn apply-article-title (db edit)
            match
              &map:get (:articles db) (:id edit)
              (:none) (ApplyOutcome :db db :dirty false)
              (:some art)
                let
                    next-art $ ArticleRecord :id (:id art) :title (:title edit) :paragraphs $ :paragraphs art
                    next-db $ TabletwoDb :sessions (:sessions db) :users (:users db) :articles $ assoc (:articles db) (:id edit) next-art
                  ApplyOutcome :db next-db :dirty true
          :examples $ []
          :schema $ quote $ Fn TabletwoDb ArticleTitleEdit (-> ApplyOutcome)
        'apply-connect $ %{} 'CodeEntry (:doc "|Register a new session in TabletwoDb.")
          :code $ quote $ defn apply-connect (db sid)
            let
                next-db $ TabletwoDb :sessions
                  assoc (:sessions db) sid $ empty-session sid
                  , :users (:users db) :articles $ :articles db
              ApplyOutcome :db next-db :dirty false
          :examples $ []
          :schema $ quote $ Fn TabletwoDb Number (-> ApplyOutcome)
        'apply-disconnect $ %{} 'CodeEntry (:doc "|Remove a closed session from TabletwoDb.")
          :code $ quote $ defn apply-disconnect (db sid)
            let
                next-db $ TabletwoDb :sessions
                  dissoc (:sessions db) sid
                  , :users (:users db) :articles $ :articles db
              ApplyOutcome :db next-db :dirty false
          :examples $ []
          :schema $ quote $ Fn TabletwoDb Number (-> ApplyOutcome)
        'apply-paragraph-append-to $ %{} 'CodeEntry
          :doc "|Append a new paragraph immediately after base-key."
          :code $ quote $ defn apply-paragraph-append-to (db sid base-key op-id op-time)
            match
              &map:get (:sessions db) sid
              (:none) (ApplyOutcome :db db :dirty false)
              (:some sess)
                match (:article-id sess)
                  (:none) (ApplyOutcome :db db :dirty false)
                  (:some aid)
                    match
                      &map:get (:articles db) aid
                      (:none) (ApplyOutcome :db db :dirty false)
                      (:some art)
                        let
                            paras $ :paragraphs art
                          if
                            not $ &map:contains? paras base-key
                            ApplyOutcome :db db :dirty false
                            let
                                new-key $ bkey/key-after paras base-key
                                next-para $ ParagraphRecord :id op-id :content | :time op-time
                                next-art $ ArticleRecord :id (:id art) :title (:title art) :paragraphs $ assoc paras new-key next-para
                                next-sess $ TabletwoSession :id (:id sess) :user-id (:user-id sess) :nickname (:nickname sess) :router (:router sess) :messages (:messages sess) :article-id (:article-id sess) :paragraph-id $ Some new-key
                                next-db $ TabletwoDb :sessions
                                  assoc (:sessions db) sid next-sess
                                  , :users (:users db) :articles $ assoc (:articles db) aid next-art
                              ApplyOutcome :db next-db :dirty true
          :examples $ []
          :schema $ quote $ Fn TabletwoDb Number String String Number (-> ApplyOutcome)
        'apply-paragraph-content $ %{} 'CodeEntry (:doc "|Update paragraph text content and timestamp.")
          :code $ quote $ defn apply-paragraph-content (db sid edit)
            match
              &map:get (:sessions db) sid
              (:none) (ApplyOutcome :db db :dirty false)
              (:some sess)
                match (:article-id sess)
                  (:none) (ApplyOutcome :db db :dirty false)
                  (:some aid)
                    match
                      &map:get (:articles db) aid
                      (:none) (ApplyOutcome :db db :dirty false)
                      (:some art)
                        let
                            pid $ :id edit
                            paras $ :paragraphs art
                            prev-para $ .unwrap-or (&map:get paras pid)
                              ParagraphRecord :id pid :content | :time $ :time edit
                            next-para $ ParagraphRecord :id (:id prev-para) :content (:text edit) :time $ :time edit
                            next-art $ ArticleRecord :id (:id art) :title (:title art) :paragraphs $ assoc paras pid next-para
                            next-db $ TabletwoDb :sessions (:sessions db) :users (:users db) :articles $ assoc (:articles db) aid next-art
                          ApplyOutcome :db next-db :dirty true
          :examples $ []
          :schema $ quote $ Fn TabletwoDb Number ParagraphContentEdit (-> ApplyOutcome)
        'apply-paragraph-edit $ %{} 'CodeEntry
          :doc "|Mark paragraph active in session and bump edit timestamp."
          :code $ quote $ defn apply-paragraph-edit (db sid pid op-time)
            match
              &map:get (:sessions db) sid
              (:none) (ApplyOutcome :db db :dirty false)
              (:some sess)
                let
                    next-sess $ TabletwoSession :id (:id sess) :user-id (:user-id sess) :nickname (:nickname sess) :router (:router sess) :messages (:messages sess) :article-id (:article-id sess) :paragraph-id $ Some pid
                    next-articles $ match (:article-id sess)
                      (:none) (:articles db)
                      (:some aid)
                        match
                          &map:get (:articles db) aid
                          (:none) (:articles db)
                          (:some art)
                            match
                              &map:get (:paragraphs art) pid
                              (:none) (:articles db)
                              (:some p)
                                let
                                    next-p $ ParagraphRecord :id (:id p) :content (:content p) :time op-time
                                    next-art $ ArticleRecord :id (:id art) :title (:title art) :paragraphs $ assoc (:paragraphs art) pid next-p
                                  assoc (:articles db) aid next-art
                    next-db $ TabletwoDb :sessions
                      assoc (:sessions db) sid next-sess
                      , :users (:users db) :articles next-articles
                  ApplyOutcome :db next-db :dirty true
          :examples $ []
          :schema $ quote $ Fn TabletwoDb Number String Number (-> ApplyOutcome)
        'apply-paragraph-finish-editing $ %{} 'CodeEntry (:doc "|Clear session active paragraph focus.")
          :code $ quote $ defn apply-paragraph-finish-editing (db sid)
            match
              &map:get (:sessions db) sid
              (:none) (ApplyOutcome :db db :dirty false)
              (:some sess)
                let
                    next-sess $ TabletwoSession :id (:id sess) :user-id (:user-id sess) :nickname (:nickname sess) :router (:router sess) :messages (:messages sess) :article-id (:article-id sess) :paragraph-id None
                  update-session-in-db db sid next-sess false
          :examples $ []
          :schema $ quote $ Fn TabletwoDb Number (-> ApplyOutcome)
        'apply-paragraph-move $ %{} 'CodeEntry
          :doc "|Move paragraph target relative to base key via bisection-key."
          :code $ quote $ defn apply-paragraph-move (db sid mv)
            match
              &map:get (:sessions db) sid
              (:none) (ApplyOutcome :db db :dirty false)
              (:some sess)
                match (:article-id sess)
                  (:none) (ApplyOutcome :db db :dirty false)
                  (:some aid)
                    match
                      &map:get (:articles db) aid
                      (:none) (ApplyOutcome :db db :dirty false)
                      (:some art)
                        let
                            target-key $ :target mv
                            base-key $ :base mv
                            paras $ :paragraphs art
                          if
                            or (&= target-key base-key)
                              not $ &map:contains? paras base-key
                            ApplyOutcome :db db :dirty false
                            match (&map:get paras target-key)
                              (:none) (ApplyOutcome :db db :dirty false)
                              (:some para)
                                let
                                    new-key $ if
                                      > (&str:compare target-key base-key) 0
                                      bkey/key-before paras base-key
                                      bkey/key-after paras base-key
                                    next-paras $ -> paras (assoc new-key para) (dissoc target-key)
                                    next-focus $ match (:paragraph-id sess)
                                      (:none) None
                                      (:some _) (Some new-key)
                                    next-art $ ArticleRecord :id (:id art) :title (:title art) :paragraphs next-paras
                                    next-sess $ TabletwoSession :id (:id sess) :user-id (:user-id sess) :nickname (:nickname sess) :router (:router sess) :messages (:messages sess) :article-id (:article-id sess) :paragraph-id next-focus
                                    next-db $ TabletwoDb :sessions
                                      assoc (:sessions db) sid next-sess
                                      , :users (:users db) :articles $ assoc (:articles db) aid next-art
                                  ApplyOutcome :db next-db :dirty true
          :examples $ []
          :schema $ quote $ Fn TabletwoDb Number MoveKeys (-> ApplyOutcome)
        'apply-paragraph-prepend $ %{} 'CodeEntry (:doc "|Prepend a new paragraph to the current article.")
          :code $ quote $ defn apply-paragraph-prepend (db sid op-id op-time)
            match
              &map:get (:sessions db) sid
              (:none) (ApplyOutcome :db db :dirty false)
              (:some sess)
                match (:article-id sess)
                  (:none) (ApplyOutcome :db db :dirty false)
                  (:some aid)
                    match
                      &map:get (:articles db) aid
                      (:none) (ApplyOutcome :db db :dirty false)
                      (:some art)
                        let
                            paras $ :paragraphs art
                            new-key $ bkey/key-prepend paras
                            next-para $ ParagraphRecord :id op-id :content | :time op-time
                            next-art $ ArticleRecord :id (:id art) :title (:title art) :paragraphs $ assoc paras new-key next-para
                            next-sess $ TabletwoSession :id (:id sess) :user-id (:user-id sess) :nickname (:nickname sess) :router (:router sess) :messages (:messages sess) :article-id (:article-id sess) :paragraph-id $ Some new-key
                            next-db $ TabletwoDb :sessions
                              assoc (:sessions db) sid next-sess
                              , :users (:users db) :articles $ assoc (:articles db) aid next-art
                          ApplyOutcome :db next-db :dirty true
          :examples $ []
          :schema $ quote $ Fn TabletwoDb Number String Number (-> ApplyOutcome)
        'apply-paragraph-remove $ %{} 'CodeEntry
          :doc "|Remove a paragraph by bisection key and clear focus."
          :code $ quote $ defn apply-paragraph-remove (db sid pid)
            match
              &map:get (:sessions db) sid
              (:none) (ApplyOutcome :db db :dirty false)
              (:some sess)
                match (:article-id sess)
                  (:none) (ApplyOutcome :db db :dirty false)
                  (:some aid)
                    match
                      &map:get (:articles db) aid
                      (:none) (ApplyOutcome :db db :dirty false)
                      (:some art)
                        let
                            next-art $ ArticleRecord :id (:id art) :title (:title art) :paragraphs $ dissoc (:paragraphs art) pid
                            next-sess $ TabletwoSession :id (:id sess) :user-id (:user-id sess) :nickname (:nickname sess) :router (:router sess) :messages (:messages sess) :article-id (:article-id sess) :paragraph-id None
                            next-db $ TabletwoDb :sessions
                              assoc (:sessions db) sid next-sess
                              , :users (:users db) :articles $ assoc (:articles db) aid next-art
                          ApplyOutcome :db next-db :dirty true
          :examples $ []
          :schema $ quote $ Fn TabletwoDb Number String (-> ApplyOutcome)
        'apply-router-change $ %{} 'CodeEntry (:doc "|Update session router state.")
          :code $ quote $ defn apply-router-change (db sid next-router)
            let
                sess $ .unwrap-or
                  &map:get (:sessions db) sid
                  empty-session sid
                next-sess $ TabletwoSession :id (:id sess) :user-id (:user-id sess) :nickname (:nickname sess) :router next-router :messages (:messages sess) :article-id (:article-id sess) :paragraph-id $ :paragraph-id sess
              update-session-in-db db sid next-sess false
          :examples $ []
          :schema $ quote $ Fn TabletwoDb Number cr/RouterState (-> ApplyOutcome)
        'apply-session-remove-message $ %{} 'CodeEntry (:doc "|Dismiss feedback message from session.")
          :code $ quote $ defn apply-session-remove-message (db sid mid)
            match
              &map:get (:sessions db) sid
              (:none) (ApplyOutcome :db db :dirty false)
              (:some sess)
                let
                    next-sess $ TabletwoSession :id (:id sess) :user-id (:user-id sess) :nickname (:nickname sess) :router (:router sess) :messages
                      dissoc (:messages sess) mid
                      , :article-id (:article-id sess) :paragraph-id $ :paragraph-id sess
                  update-session-in-db db sid next-sess false
          :examples $ []
          :schema $ quote $ Fn TabletwoDb Number String (-> ApplyOutcome)
        'apply-session-view-article $ %{} 'CodeEntry (:doc "|Switch session to viewing target article.")
          :code $ quote $ defn apply-session-view-article (db sid aid)
            let
                sess $ .unwrap-or
                  &map:get (:sessions db) sid
                  empty-session sid
                next-router $ cr/RouterState :name :article :data None :title None
                next-sess $ TabletwoSession :id (:id sess) :user-id (:user-id sess) :nickname (:nickname sess) :router next-router :messages (:messages sess) :article-id (Some aid) :paragraph-id None
              update-session-in-db db sid next-sess false
          :examples $ []
          :schema $ quote $ Fn TabletwoDb Number String (-> ApplyOutcome)
        'apply-user-log-in $ %{} 'CodeEntry
          :doc "|Authenticate session against stored user and calcit.std.pure/md5."
          :code $ quote $ defn apply-user-log-in (db creds sid op-id)
            let
                sess $ .unwrap-or
                  &map:get (:sessions db) sid
                  empty-session sid
                username $ :username creds
                password $ :password creds
                next-sess $ match
                  cr/find-user-by-name (:users db) username
                  (:none)
                    add-session-msg sess op-id $ edn/cat $ [] "|No user named: " username
                  (:some u)
                    if
                      &= (:password u) (md5 password)
                      TabletwoSession :id (:id sess) :user-id
                        Some $ :id u
                        , :nickname (:nickname sess) :router (:router sess) :messages (:messages sess) :article-id (:article-id sess) :paragraph-id $ :paragraph-id sess
                      add-session-msg sess op-id $ edn/cat $ [] "|Wrong password for " username
              update-session-in-db db sid next-sess false
          :examples $ []
          :schema $ quote $ Fn TabletwoDb cr/CredentialsPair Number String (-> ApplyOutcome)
        'apply-user-log-out $ %{} 'CodeEntry (:doc "|Clear authenticated user on session.")
          :code $ quote $ defn apply-user-log-out (db sid)
            match
              &map:get (:sessions db) sid
              (:none) (ApplyOutcome :db db :dirty false)
              (:some sess)
                let
                    next-sess $ TabletwoSession :id (:id sess) :user-id None :nickname (:nickname sess) :router (:router sess) :messages (:messages sess) :article-id (:article-id sess) :paragraph-id $ :paragraph-id sess
                  update-session-in-db db sid next-sess false
          :examples $ []
          :schema $ quote $ Fn TabletwoDb Number (-> ApplyOutcome)
        'apply-user-sign-up $ %{} 'CodeEntry
          :doc "|Register a new user with calcit.std.pure/md5 digest."
          :code $ quote $ defn apply-user-sign-up (db creds sid op-id)
            let
                sess $ .unwrap-or
                  &map:get (:sessions db) sid
                  empty-session sid
                username $ :username creds
                password $ :password creds
              match
                cr/find-user-by-name (:users db) username
                (:some _)
                  update-session-in-db db sid
                    add-session-msg sess op-id $ edn/cat $ [] "|Name is taken: " username
                    , false
                (:none)
                  let
                      new-user $ cr/UserRecord :id op-id :name username :nickname (Some username) :avatar None :password $ md5 password
                      next-sess $ TabletwoSession :id (:id sess) :user-id (Some op-id) :nickname (:nickname sess) :router (:router sess) :messages (:messages sess) :article-id (:article-id sess) :paragraph-id $ :paragraph-id sess
                      next-db $ TabletwoDb :sessions
                        assoc (:sessions db) sid next-sess
                        , :users
                          assoc (:users db) op-id new-user
                          , :articles $ :articles db
                    ApplyOutcome :db next-db :dirty true
          :examples $ []
          :schema $ quote $ Fn TabletwoDb cr/CredentialsPair Number String (-> ApplyOutcome)
        'apply-wire-op $ %{} 'CodeEntry
          :doc "|Apply closed WireOp to TabletwoDb returning ApplyOutcome."
          :code $ quote $ defn apply-wire-op (db op sid op-id op-time)
            match op
              (:session/remove-message mid) (apply-session-remove-message db sid mid)
              (:session/view-article aid) (apply-session-view-article db sid aid)
              (:user/log-in creds) (apply-user-log-in db creds sid op-id)
              (:user/sign-up creds) (apply-user-sign-up db creds sid op-id)
              (:user/log-out) (apply-user-log-out db sid)
              (:router/change next-router) (apply-router-change db sid next-router)
              (:paragraph/prepend) (apply-paragraph-prepend db sid op-id op-time)
              (:paragraph/append-to key) (apply-paragraph-append-to db sid key op-id op-time)
              (:paragraph/content edit) (apply-paragraph-content db sid edit)
              (:paragraph/remove pid) (apply-paragraph-remove db sid pid)
              (:paragraph/move mv) (apply-paragraph-move db sid mv)
              (:paragraph/edit pid) (apply-paragraph-edit db sid pid op-time)
              (:paragraph/finish-editing) (apply-paragraph-finish-editing db sid)
              (:article/create title) (apply-article-create db title op-id)
              (:article/remove-one aid) (apply-article-remove db aid)
              (:article/title edit) (apply-article-title db edit)
          :examples $ []
          :schema $ quote $ Fn TabletwoDb WireOp Number String Number (-> ApplyOutcome)
          :tests $ [] $ %{} 'TestEntry
            :name |sign-up-article-paragraph-and-snapshot-roundtrip
            :code $ quote $ do
              let
                  db0 $ :db $ apply-connect (empty-db) 1
                  o1 $ apply-wire-op db0
                    WireOp :user/sign-up $ cr/CredentialsPair :username |ada :password |secret
                    , 1 |op-1 100
                  db1 $ :db o1
                  o2 $ apply-wire-op db1 (WireOp :article/create |Notes) 1 |op-2 101
                  db2 $ :db o2
                  o3 $ apply-wire-op db2 (WireOp :session/view-article |op-2) 1 |op-3 102
                  db3 $ :db o3
                  o4 $ apply-wire-op db3 (WireOp :paragraph/prepend) 1 |op-4 103
                  db4 $ :db o4
                  snap $ fmt-db-snapshot db4
                assert= true $ :dirty o1
                assert= true $ :dirty o2
                assert= true $ :dirty o4
                match (parse-db-snapshot snap)
                  (:err msg) (raise msg)
                  (:ok restored)
                    do
                      assert= 1 $ &map:count $ :users restored
                      assert= 1 $ &map:count $ :articles restored
                      assert= 0 $ &map:count $ :sessions restored
                      let
                          art $ .unwrap $ &map:get (:articles restored) |op-2
                        assert= |Notes $ :title art
                        assert= 1 $ &map:count $ :paragraphs art
            :tags $ #{} :wasi-server
        'apply-wire-op-db $ %{} 'CodeEntry
          :doc "|Pure TabletwoDb reducer adapter compatible with cumulo-reel.core/reel-reducer-pure."
          :code $ quote $ defn apply-wire-op-db (db op sid op-id op-time)
            :db $ apply-wire-op db op sid op-id op-time
          :examples $ []
          :schema $ quote $ Fn TabletwoDb WireOp Number String Number (-> TabletwoDb)
        'empty-db $ %{} 'CodeEntry (:doc "|Construct empty TabletwoDb.")
          :code $ quote $ defn empty-db ()
            TabletwoDb :sessions ({}) :users ({}) :articles $ {}
          :examples $ []
          :schema $ quote $ Fn (-> TabletwoDb)
        'empty-session $ %{} 'CodeEntry
          :doc "|Construct initial unauthenticated TabletwoSession."
          :code $ quote $ defn empty-session (sid)
            TabletwoSession :id sid :user-id None :nickname None :router (cr/default-router) :messages ({}) :article-id None :paragraph-id None
          :examples $ []
          :schema $ quote $ Fn Number (-> TabletwoSession)
        'fmt-article $ %{} 'CodeEntry (:doc "|Format ArticleRecord as plain {} Cirru EDN map.")
          :code $ quote $ defn fmt-article (a)
            fmt-nested-map $ []
              edn/cat $ [] "|(:id "
                edn/fmt-str $ :id a
                , "|)"
              edn/cat $ [] "|(:title "
                edn/fmt-str $ :title a
                , "|)"
              edn/cat $ [] "|(:paragraphs "
                fmt-paragraphs-map $ :paragraphs a
                , "|)"
          :examples $ []
          :schema $ quote $ Fn ArticleRecord (-> String)
        'fmt-articles-map $ %{} 'CodeEntry
          :doc "|Format Map String ArticleRecord as plain {} Cirru EDN map."
          :code $ quote $ defn fmt-articles-map (m)
            fmt-nested-map $ &map:fold-kv m ([])
              fn (acc k a)
                append acc $ edn/cat $ [] "|(" (edn/fmt-str k) "| " (fmt-article a) "|)"
          :examples $ []
          :schema $ quote $ Fn (Map String ArticleRecord) (-> String)
        'fmt-db-snapshot $ %{} 'CodeEntry
          :doc "|Format TabletwoDb into storage.cirru plain {} Cirru EDN."
          :code $ quote $ defn fmt-db-snapshot (db)
            let
                users-entries $ &map:fold-kv (:users db) ([])
                  fn (acc k u)
                    append acc $ edn/cat $ [] "|(" (edn/fmt-str k) "| " (fmt-user-record u) "|)"
                articles-entries $ &map:fold-kv (:articles db) ([])
                  fn (acc k a)
                    append acc $ edn/cat $ [] "|(" (edn/fmt-str k) "| " (fmt-article a) "|)"
              edn/fmt-map-entries $ [] "|(:sessions ({}))"
                edn/cat $ [] "|(:users " (fmt-nested-map users-entries) "|)"
                edn/cat $ [] "|(:articles " (fmt-nested-map articles-entries) "|)"
          :examples $ []
          :schema $ quote $ Fn TabletwoDb (-> String)
        'fmt-nested-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn fmt-nested-map (entries)
            if
              &= (&list:count entries) 0
              , "|({})" $ edn/cat $ [] "|({} " (diff/join-spaces entries) "|)"
          :examples $ []
          :schema $ quote $ Fn (List String) (-> String)
        'fmt-paragraph $ %{} 'CodeEntry
          :doc "|Format ParagraphRecord as plain {} Cirru EDN map."
          :code $ quote $ defn fmt-paragraph (p)
            fmt-nested-map $ []
              edn/cat $ [] "|(:id "
                edn/fmt-str $ :id p
                , "|)"
              edn/cat $ [] "|(:content "
                edn/fmt-str $ :content p
                , "|)"
              edn/cat $ [] "|(:time "
                edn/fmt-num $ :time p
                , "|)"
          :examples $ []
          :schema $ quote $ Fn ParagraphRecord (-> String)
        'fmt-paragraphs-map $ %{} 'CodeEntry
          :doc "|Format Map String ParagraphRecord as plain {} Cirru EDN map."
          :code $ quote $ defn fmt-paragraphs-map (m)
            fmt-nested-map $ &map:fold-kv m ([])
              fn (acc k p)
                append acc $ edn/cat $ [] "|(" (edn/fmt-str k) "| " (fmt-paragraph p) "|)"
          :examples $ []
          :schema $ quote $ Fn (Map String ParagraphRecord) (-> String)
        'fmt-user-record $ %{} 'CodeEntry (:doc "|Format cr/UserRecord as plain {} Cirru EDN map.")
          :code $ quote $ defn fmt-user-record (u)
            fmt-nested-map $ []
              edn/cat $ [] "|(:id "
                edn/fmt-str $ :id u
                , "|)"
              edn/cat $ [] "|(:name "
                edn/fmt-str $ :name u
                , "|)"
              edn/cat $ [] "|(:nickname "
                edn/fmt-opt-str $ :nickname u
                , "|)"
              edn/cat $ [] "|(:avatar "
                edn/fmt-opt-str $ :avatar u
                , "|)"
              edn/cat $ [] "|(:password "
                edn/fmt-str $ :password u
                , "|)"
          :examples $ []
          :schema $ quote $ Fn cr/UserRecord (-> String)
        'format-patch-map-frame $ %{} 'CodeEntry
          :doc "|Diff prev? and next TwigVal into Tabletwo map patch frame {} (:kind :patch) (:data ...)."
          :code $ quote $ defn format-patch-map-frame (prev? next-view)
            let
                changes $ match prev?
                  (:none)
                    [] $ diff/TwigChange :replace next-view
                  (:some prev-view) (diff/diff-twig-val prev-view next-view)
              if
                &= 0 $ &list:count changes
                , None $ Some $ edn/cat
                  [] "|{} (:kind :patch) (:data ([] "
                    diff/join-spaces $ diff/fmt-change-list changes 0 (&list:count changes) ([])
                    , "|))"
          :examples $ []
          :schema $ quote $ Fn (Option diff/TwigVal) diff/TwigVal
            -> $ Option String
        'opt-str-field $ %{} 'CodeEntry
          :doc "|Decode optional nullable String field from EdnNode :map."
          :code $ quote $ defn opt-str-field (doc map-idx key-tag)
            match (edn/map-get-tag doc map-idx key-tag)
              (:none) (Result :ok None)
              (:some v-idx) (edn/as-opt-string doc v-idx)
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc Number String
            -> $ Result (Option String) String
        'opt-str= $ %{} 'CodeEntry
          :doc "|Structural equality for Option String without generic equals."
          :code $ quote $ defn opt-str= (a b)
            match a
              (:none)
                match b
                  (:none) true
                  (:some _) false
              (:some sa)
                match b
                  (:none) false
                  (:some sb) (&= sa sb)
          :examples $ []
          :schema $ quote $ Fn (Option String) (Option String) (-> Bool)
        'parse-article-record $ %{} 'CodeEntry
          :doc "|Decode persisted ArticleRecord from storage.cirru."
          :code $ quote $ defn parse-article-record (doc idx fallback-id)
            let
                id-res $ match (edn/map-get-tag doc idx |id)
                  (:none) (Result :ok fallback-id)
                  (:some v-idx)
                    match (edn/as-opt-string doc v-idx)
                      (:err msg) (Result :err msg)
                      (:ok opt-id)
                        Result :ok $ .unwrap-or opt-id fallback-id
                title-res $ match (edn/map-get-tag doc idx |title)
                  (:none) (Result :ok |)
                  (:some v-idx)
                    match (edn/as-opt-string doc v-idx)
                      (:err msg) (Result :err msg)
                      (:ok opt-t)
                        Result :ok $ .unwrap-or opt-t |
                paras-res $ match (edn/map-get-tag doc idx |paragraphs)
                  (:none)
                    Result :ok $ {}
                  (:some v-idx)
                    match (edn/node-at doc v-idx)
                      (:nil)
                        Result :ok $ {}
                      _ $ parse-paragraphs-map doc v-idx
              match id-res
                (:err msg) (Result :err msg)
                (:ok aid)
                  match title-res
                    (:err msg) (Result :err msg)
                    (:ok title)
                      match paras-res
                        (:err msg) (Result :err msg)
                        (:ok paras)
                          Result :ok $ ArticleRecord :id aid :title title :paragraphs paras
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc Number String
            -> $ Result ArticleRecord String
        'parse-article-title $ %{} 'CodeEntry
          :doc "|Decode ArticleTitleEdit from :article/title map payload."
          :code $ quote $ defn parse-article-title (doc idx)
            match (req-str-field doc idx |id |article/title)
              (:err msg) (Result :err msg)
              (:ok aid)
                match (req-str-field doc idx |title |article/title)
                  (:err msg) (Result :err msg)
                  (:ok title)
                    Result :ok $ ArticleTitleEdit :id aid :title title
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc Number
            -> $ Result ArticleTitleEdit String
        'parse-articles-loop $ %{} 'CodeEntry
          :doc "|Decode Map String ArticleRecord entries recursively."
          :code $ quote $ defn parse-articles-loop (doc pairs pos n acc)
            if (&>= pos n) (Result :ok acc)
              let
                  p $ &list:nth pairs pos
                match
                  edn/as-string doc $ :key p
                  (:err msg) (Result :err msg)
                  (:ok k)
                    match
                      parse-article-record doc (:val p) k
                      (:err msg) (Result :err msg)
                      (:ok rec)
                        parse-articles-loop doc pairs (&+ pos 1) n $ assoc acc k rec
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc (List edn/EdnMapPair) Number Number (Map String ArticleRecord)
            -> $ Result (Map String ArticleRecord) String
        'parse-articles-map $ %{} 'CodeEntry
          :doc "|Decode Map String ArticleRecord from storage.cirru."
          :code $ quote $ defn parse-articles-map (doc idx)
            match (edn/map-pairs doc idx)
              (:err msg) (Result :err msg)
              (:ok pairs)
                parse-articles-loop doc pairs 0 (&list:count pairs) ({})
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc Number
            -> $ Result (Map String ArticleRecord) String
        'parse-credentials-pair $ %{} 'CodeEntry
          :doc "|Decode [username password] pair from EdnDoc index."
          :code $ quote $ defn parse-credentials-pair (doc idx)
            match (edn/as-vec doc idx)
              (:err msg) (Result :err msg)
              (:ok items)
                if
                  &< (&list:count items) 2
                  Result :err "|Expected [username password]"
                  match
                    edn/as-string doc $ &list:nth items 0
                    (:err msg) (Result :err msg)
                    (:ok username)
                      match
                        edn/as-string doc $ &list:nth items 1
                        (:err msg) (Result :err msg)
                        (:ok password)
                          Result :ok $ cr/CredentialsPair :username username :password password
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc Number
            -> $ Result cr/CredentialsPair String
        'parse-db-snapshot $ %{} 'CodeEntry
          :doc "|Parse storage.cirru Cirru EDN text into closed TabletwoDb."
          :code $ quote $ defn parse-db-snapshot (edn-text)
            if (&= edn-text |)
              Result :ok $ empty-db
              match (edn/parse-cirru-edn-doc edn-text)
                (:err msg) (Result :err msg)
                (:ok doc)
                  let
                      root $ :root doc
                      users-res $ match (edn/map-get-tag doc root |users)
                        (:none)
                          Result :ok $ {}
                        (:some u-idx)
                          match (edn/map-pairs doc u-idx)
                            (:err msg) (Result :err msg)
                            (:ok pairs)
                              parse-users-loop doc pairs 0 (&list:count pairs) ({})
                      articles-res $ match (edn/map-get-tag doc root |articles)
                        (:none)
                          Result :ok $ {}
                        (:some a-idx) (parse-articles-map doc a-idx)
                    match users-res
                      (:err msg) (Result :err msg)
                      (:ok users)
                        match articles-res
                          (:err msg) (Result :err msg)
                          (:ok articles)
                            Result :ok $ TabletwoDb :sessions ({}) :users users :articles articles
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result TabletwoDb String
        'parse-move-keys $ %{} 'CodeEntry
          :doc "|Decode MoveKeys from :paragraph/move map payload."
          :code $ quote $ defn parse-move-keys (doc idx)
            match (req-str-field doc idx |target |move)
              (:err msg) (Result :err msg)
              (:ok target-key)
                match (req-str-field doc idx |base |move)
                  (:err msg) (Result :err msg)
                  (:ok base-key)
                    Result :ok $ MoveKeys :target target-key :base base-key
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc Number
            -> $ Result MoveKeys String
        'parse-paragraph-content $ %{} 'CodeEntry
          :doc "|Decode ParagraphContentEdit from :paragraph/content map payload."
          :code $ quote $ defn parse-paragraph-content (doc idx)
            match (req-str-field doc idx |id |paragraph/content)
              (:err msg) (Result :err msg)
              (:ok pid)
                match (req-num-field doc idx |time |paragraph/content)
                  (:err msg) (Result :err msg)
                  (:ok time)
                    match (req-str-field doc idx |text |paragraph/content)
                      (:err msg) (Result :err msg)
                      (:ok text)
                        Result :ok $ ParagraphContentEdit :id pid :time time :text text
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc Number
            -> $ Result ParagraphContentEdit String
        'parse-paragraph-record $ %{} 'CodeEntry
          :doc "|Decode persisted ParagraphRecord from storage.cirru."
          :code $ quote $ defn parse-paragraph-record (doc idx fallback-id)
            match (edn/as-string doc idx)
              (:ok _) (Result :err "|Expected paragraph map")
              (:err _)
                let
                    id-res $ match (edn/map-get-tag doc idx |id)
                      (:none) (Result :ok fallback-id)
                      (:some v-idx)
                        match (edn/as-opt-string doc v-idx)
                          (:err msg) (Result :err msg)
                          (:ok opt-id)
                            Result :ok $ .unwrap-or opt-id fallback-id
                    content-res $ match (edn/map-get-tag doc idx |content)
                      (:none) (Result :ok |)
                      (:some v-idx)
                        match (edn/as-opt-string doc v-idx)
                          (:err msg) (Result :err msg)
                          (:ok opt-c)
                            Result :ok $ .unwrap-or opt-c |
                    time-res $ match (edn/map-get-tag doc idx |time)
                      (:none) (Result :ok 0)
                      (:some v-idx)
                        match (edn/node-at doc v-idx)
                          (:nil) (Result :ok 0)
                          _ $ edn/as-number doc v-idx
                  match id-res
                    (:err msg) (Result :err msg)
                    (:ok pid)
                      match content-res
                        (:err msg) (Result :err msg)
                        (:ok content)
                          match time-res
                            (:err msg) (Result :err msg)
                            (:ok time)
                              Result :ok $ ParagraphRecord :id pid :content content :time time
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc Number String
            -> $ Result ParagraphRecord String
        'parse-paragraphs-loop $ %{} 'CodeEntry
          :doc "|Decode Map String ParagraphRecord entries recursively."
          :code $ quote $ defn parse-paragraphs-loop (doc pairs pos n acc)
            if (&>= pos n) (Result :ok acc)
              let
                  p $ &list:nth pairs pos
                match
                  edn/as-string doc $ :key p
                  (:err msg) (Result :err msg)
                  (:ok k)
                    match
                      parse-paragraph-record doc (:val p) k
                      (:err msg) (Result :err msg)
                      (:ok rec)
                        parse-paragraphs-loop doc pairs (&+ pos 1) n $ assoc acc k rec
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc (List edn/EdnMapPair) Number Number (Map String ParagraphRecord)
            -> $ Result (Map String ParagraphRecord) String
        'parse-paragraphs-map $ %{} 'CodeEntry
          :doc "|Decode Map String ParagraphRecord from article map."
          :code $ quote $ defn parse-paragraphs-map (doc idx)
            match (edn/map-pairs doc idx)
              (:err msg) (Result :err msg)
              (:ok pairs)
                parse-paragraphs-loop doc pairs 0 (&list:count pairs) ({})
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc Number
            -> $ Result (Map String ParagraphRecord) String
        'parse-reel-op $ %{} 'CodeEntry
          :doc "|Parse Tabletwo ws-edn wire message into cumulo-reel.core/ReelOp WireOp."
          :code $ quote $ defn parse-reel-op (payload)
            match (edn/parse-cirru-edn-doc payload)
              (:err msg) (Result :err msg)
              (:ok doc)
                let
                    root $ :root doc
                  match (edn/node-at doc root)
                    (:map _)
                      match (edn/map-get-tag doc root |kind)
                        (:none) (Result :err "|Expected wire map with :kind :op")
                        (:some kind-idx)
                          match (edn/as-tag doc kind-idx)
                            (:err msg) (Result :err msg)
                            (:ok kind-tag)
                              if (not= kind-tag |op)
                                Result :err $ edn/cat $ [] "|Expected :kind :op, got :" kind-tag
                                match (edn/map-get-tag doc root |op)
                                  (:none) (Result :err "|Missing :op in wire map")
                                  (:some op-idx)
                                    match (edn/as-tag doc op-idx)
                                      (:err msg) (Result :err msg)
                                      (:ok op-name)
                                        let
                                            data? $ edn/map-get-tag doc root |data
                                          cond
                                              = op-name |reel/reset
                                              Result :ok $ reel/ReelOp :reset
                                            (= op-name |reel/merge)
                                              Result :ok $ reel/ReelOp :merge
                                            true $ match (parse-wire-op-by-tag doc op-name data?)
                                              (:err msg) (Result :err msg)
                                              (:ok wop)
                                                Result :ok $ reel/ReelOp :domain wop
                    (:tuple items)
                      if
                        &= (&list:count items) 0
                        Result :err "|Empty wire tuple"
                        match
                          edn/as-tag doc $ &list:nth items 0
                          (:err _) (Result :err "|Expected wire map with :kind :op")
                          (:ok op-name)
                            cond
                                = op-name |reel/reset
                                Result :ok $ reel/ReelOp :reset
                              (= op-name |reel/merge)
                                Result :ok $ reel/ReelOp :merge
                              true $ Result :err "|Expected wire map with :kind :op"
                    _ $ Result :err "|Expected wire map with :kind :op"
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result (reel/ReelOp WireOp) String
          :tests $ [] $ %{} 'TestEntry (:name |parse-tabletwo-wire-ops)
            :code $ quote $ do
              assert=
                Result :ok $ reel/ReelOp :domain $ WireOp :user/sign-up (cr/CredentialsPair :username |ada :password |pw)
                parse-reel-op "|{} (:kind :op) (:op :user/sign-up) (:data ([] |ada |pw))"
              assert=
                Result :ok $ reel/ReelOp :domain $ WireOp :paragraph/prepend
                parse-reel-op "|{} (:kind :op) (:op :paragraph/prepend)"
              assert=
                Result :ok $ reel/ReelOp :domain $ WireOp :paragraph/move (MoveKeys :target |b :base |a)
                parse-reel-op "|{} (:kind :op) (:op :paragraph/move) (:data ({} (:target |b) (:base |a)))"
              assert= (Result :err "|Unknown op: :weird/op") (parse-reel-op "|{} (:kind :op) (:op :weird/op) (:data nil)")
            :tags $ #{} :wasi-server
        'parse-remove-message-id $ %{} 'CodeEntry (:doc "|Decode message id from String or {:id String}.")
          :code $ quote $ defn parse-remove-message-id (doc idx)
            match (edn/node-at doc idx)
              (:string s) (Result :ok s)
              (:map _) (req-str-field doc idx |id |session/remove-message)
              _ $ Result :err "|Expected message id string or map"
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc Number
            -> $ Result String String
        'parse-router-state $ %{} 'CodeEntry (:doc "|Decode RouterState from ws-edn map payload.")
          :code $ quote $ defn parse-router-state (doc idx)
            match (edn/map-get-tag doc idx |name)
              (:none)
                Result :ok $ cr/default-router
              (:some name-idx)
                match (edn/as-tag doc name-idx)
                  (:err msg) (Result :err msg)
                  (:ok name-tag)
                    match (opt-str-field doc idx |title)
                      (:err msg) (Result :err msg)
                      (:ok title?)
                        Result :ok $ cr/RouterState :name (route-str->tag name-tag) :data None :title title?
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc Number
            -> $ Result cr/RouterState String
        'parse-user-record $ %{} 'CodeEntry
          :doc "|Decode persisted cr/UserRecord from storage.cirru."
          :code $ quote $ defn parse-user-record (doc idx fallback-id)
            match (req-str-field doc idx |name |user)
              (:err msg) (Result :err msg)
              (:ok uname)
                let
                    uid-res $ match (edn/map-get-tag doc idx |id)
                      (:none) (Result :ok fallback-id)
                      (:some v-idx)
                        match (edn/as-opt-string doc v-idx)
                          (:err msg) (Result :err msg)
                          (:ok opt-id)
                            Result :ok $ .unwrap-or opt-id fallback-id
                    pwd-res $ match (opt-str-field doc idx |password)
                      (:err msg) (Result :err msg)
                      (:ok opt-p)
                        Result :ok $ .unwrap-or opt-p |
                  match uid-res
                    (:err msg) (Result :err msg)
                    (:ok uid)
                      match pwd-res
                        (:err msg) (Result :err msg)
                        (:ok pwd)
                          match (opt-str-field doc idx |nickname)
                            (:err msg) (Result :err msg)
                            (:ok nickname?)
                              match (opt-str-field doc idx |avatar)
                                (:err msg) (Result :err msg)
                                (:ok avatar?)
                                  Result :ok $ cr/UserRecord :id uid :name uname :nickname nickname? :avatar avatar? :password pwd
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc Number String
            -> $ Result cr/UserRecord String
        'parse-users-loop $ %{} 'CodeEntry
          :doc "|Decode Map String cr/UserRecord entries recursively."
          :code $ quote $ defn parse-users-loop (doc pairs pos n acc)
            if (&>= pos n) (Result :ok acc)
              let
                  p $ &list:nth pairs pos
                match
                  edn/as-string doc $ :key p
                  (:err msg) (Result :err msg)
                  (:ok k)
                    match
                      parse-user-record doc (:val p) k
                      (:err msg) (Result :err msg)
                      (:ok u)
                        parse-users-loop doc pairs (&+ pos 1) n $ assoc acc k u
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc (List edn/EdnMapPair) Number Number (Map String cr/UserRecord)
            -> $ Result (Map String cr/UserRecord) String
        'parse-wire-op-by-tag $ %{} 'CodeEntry
          :doc "|Dispatch Tabletwo :op tag string and optional :data index into closed WireOp."
          :code $ quote $ defn parse-wire-op-by-tag (doc op-name data?)
            cond
                = op-name |session/remove-message
                match (require-data-idx data? op-name)
                  (:err msg) (Result :err msg)
                  (:ok idx)
                    match (parse-remove-message-id doc idx)
                      (:err msg) (Result :err msg)
                      (:ok mid)
                        Result :ok $ WireOp :session/remove-message mid
              (= op-name |session/view-article)
                match (require-data-idx data? op-name)
                  (:err msg) (Result :err msg)
                  (:ok idx)
                    match (edn/as-string doc idx)
                      (:err msg) (Result :err msg)
                      (:ok aid)
                        Result :ok $ WireOp :session/view-article aid
              (= op-name |user/log-in)
                match (require-data-idx data? op-name)
                  (:err msg) (Result :err msg)
                  (:ok idx)
                    match (parse-credentials-pair doc idx)
                      (:err msg) (Result :err msg)
                      (:ok creds)
                        Result :ok $ WireOp :user/log-in creds
              (= op-name |user/sign-up)
                match (require-data-idx data? op-name)
                  (:err msg) (Result :err msg)
                  (:ok idx)
                    match (parse-credentials-pair doc idx)
                      (:err msg) (Result :err msg)
                      (:ok creds)
                        Result :ok $ WireOp :user/sign-up creds
              (= op-name |user/log-out)
                Result :ok $ WireOp :user/log-out
              (= op-name |router/change)
                match (require-data-idx data? op-name)
                  (:err msg) (Result :err msg)
                  (:ok idx)
                    match (parse-router-state doc idx)
                      (:err msg) (Result :err msg)
                      (:ok r)
                        Result :ok $ WireOp :router/change r
              (= op-name |paragraph/prepend)
                Result :ok $ WireOp :paragraph/prepend
              (= op-name |paragraph/append-to)
                match (require-data-idx data? op-name)
                  (:err msg) (Result :err msg)
                  (:ok idx)
                    match (edn/as-string doc idx)
                      (:err msg) (Result :err msg)
                      (:ok key)
                        Result :ok $ WireOp :paragraph/append-to key
              (= op-name |paragraph/content)
                match (require-data-idx data? op-name)
                  (:err msg) (Result :err msg)
                  (:ok idx)
                    match (parse-paragraph-content doc idx)
                      (:err msg) (Result :err msg)
                      (:ok edit)
                        Result :ok $ WireOp :paragraph/content edit
              (= op-name |paragraph/remove)
                match (require-data-idx data? op-name)
                  (:err msg) (Result :err msg)
                  (:ok idx)
                    match (edn/as-string doc idx)
                      (:err msg) (Result :err msg)
                      (:ok pid)
                        Result :ok $ WireOp :paragraph/remove pid
              (= op-name |paragraph/move)
                match (require-data-idx data? op-name)
                  (:err msg) (Result :err msg)
                  (:ok idx)
                    match (parse-move-keys doc idx)
                      (:err msg) (Result :err msg)
                      (:ok mv)
                        Result :ok $ WireOp :paragraph/move mv
              (= op-name |paragraph/edit)
                match (require-data-idx data? op-name)
                  (:err msg) (Result :err msg)
                  (:ok idx)
                    match (edn/as-string doc idx)
                      (:err msg) (Result :err msg)
                      (:ok pid)
                        Result :ok $ WireOp :paragraph/edit pid
              (= op-name |paragraph/finish-editing)
                Result :ok $ WireOp :paragraph/finish-editing
              (= op-name |article/create)
                match (require-data-idx data? op-name)
                  (:err msg) (Result :err msg)
                  (:ok idx)
                    match (edn/as-string doc idx)
                      (:err msg) (Result :err msg)
                      (:ok title)
                        Result :ok $ WireOp :article/create title
              (= op-name |article/remove-one)
                match (require-data-idx data? op-name)
                  (:err msg) (Result :err msg)
                  (:ok idx)
                    match (edn/as-string doc idx)
                      (:err msg) (Result :err msg)
                      (:ok aid)
                        Result :ok $ WireOp :article/remove-one aid
              (= op-name |article/title)
                match (require-data-idx data? op-name)
                  (:err msg) (Result :err msg)
                  (:ok idx)
                    match (parse-article-title doc idx)
                      (:err msg) (Result :err msg)
                      (:ok edit)
                        Result :ok $ WireOp :article/title edit
              true $ Result :err $ edn/cat ([] "|Unknown op: :" op-name)
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc String (Option Number)
            -> $ Result WireOp String
        'project-client-twig $ %{} 'CodeEntry
          :doc "|Project closed TwigVal view matching app.twig.container/twig-container."
          :code $ quote $ defn project-client-twig (db sess rlen now-ms)
            let
                base-entries $ []
                  diff/twig-entry-tag |logged-in? $ diff/TwigVal :bool $ .some? (:user-id sess)
                  diff/twig-entry-tag |session $ twig-session sess
                  diff/twig-entry-tag |reel-length $ diff/TwigVal :number rlen
              match (:user-id sess)
                (:none) (diff/TwigVal :map base-entries)
                (:some uid)
                  let
                      user-twig $ match
                        &map:get (:users db) uid
                        (:none)
                          diff/TwigVal :map $ []
                        (:some u) (cr/twig-user-view u)
                    diff/TwigVal :map $ -> base-entries
                      append $ diff/twig-entry-tag |user user-twig
                      append $ diff/twig-entry-tag |router $ twig-authed-router db sess
                      append $ diff/twig-entry-tag |count $ diff/TwigVal :number
                        &map:count $ :sessions db
                      append $ diff/twig-entry-tag |color $ diff/TwigVal :string (hex-color-from-seed now-ms)
          :examples $ []
          :schema $ quote $ Fn TabletwoDb TabletwoSession Number Number (-> diff/TwigVal)
        'project-profile-members $ %{} 'CodeEntry
          :doc "|Collect logged-in sessions as Map Number (Option String)."
          :code $ quote $ defn project-profile-members (sessions users)
            &map:fold-kv sessions ({})
              fn (acc sid sess)
                match (:user-id sess)
                  (:none) acc
                  (:some uid)
                    assoc acc sid $ resolve-user-name users uid
          :examples $ []
          :schema $ quote $ Fn (Map Number TabletwoSession) (Map String cr/UserRecord)
            -> $ Map Number $ Option String
        'reel-op-mutates-users? $ %{} 'CodeEntry
          :doc "|Determine whether a ReelOp mutates persisted state."
          :code $ quote $ defn reel-op-mutates-users? (db op _sid)
            match op
              (:reset) true
              (:merge) true
              (:domain wop)
                match wop
                  (:user/sign-up creds)
                    match
                      cr/find-user-by-name (:users db) (:username creds)
                      (:some _) false
                      (:none) true
                  (:article/create _) true
                  (:article/title _) true
                  (:article/remove-one _) true
                  (:paragraph/prepend) true
                  (:paragraph/append-to _) true
                  (:paragraph/content _) true
                  (:paragraph/remove _) true
                  (:paragraph/move _) true
                  (:paragraph/edit _) true
                  _ false
          :examples $ []
          :schema $ quote $ Fn TabletwoDb (reel/ReelOp WireOp) Number (-> Bool)
        'req-num-field $ %{} 'CodeEntry (:doc "|Decode required Number field from EdnNode :map.")
          :code $ quote $ defn req-num-field (doc map-idx key-tag label)
            match (edn/map-get-tag doc map-idx key-tag)
              (:none)
                Result :err $ edn/cat $ [] "|Missing :" key-tag "| in " label
              (:some v-idx) (edn/as-number doc v-idx)
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc Number String String
            -> $ Result Number String
        'req-str-field $ %{} 'CodeEntry (:doc "|Decode required String field from EdnNode :map.")
          :code $ quote $ defn req-str-field (doc map-idx key-tag label)
            match (edn/map-get-tag doc map-idx key-tag)
              (:none)
                Result :err $ edn/cat $ [] "|Missing :" key-tag "| in " label
              (:some v-idx) (edn/as-string doc v-idx)
          :examples $ []
          :schema $ quote $ Fn edn/EdnDoc Number String String
            -> $ Result String String
        'require-data-idx $ %{} 'CodeEntry
          :doc "|Require :data value index for payload-bearing Tabletwo wire ops."
          :code $ quote $ defn require-data-idx (data? op-name)
            match data?
              (:some idx) (Result :ok idx)
              (:none)
                Result :err $ edn/cat $ [] "|Missing :data for :" op-name
          :examples $ []
          :schema $ quote $ Fn (Option Number) String
            -> $ Result Number String
        'resolve-user-name $ %{} 'CodeEntry (:doc "|Look up Option String username for uid.")
          :code $ quote $ defn resolve-user-name (users uid)
            match (&map:get users uid)
              (:none) None
              (:some u)
                Some $ :name u
          :examples $ []
          :schema $ quote $ Fn (Map String cr/UserRecord) String
            -> $ Option String
        'route-str->tag $ %{} 'CodeEntry
          :doc "|Map known route tag names without runtime tag interning."
          :code $ quote $ defn route-str->tag (name-str)
            cond
                = name-str |home
                , :home
              (= name-str |article) :article
              (= name-str |profile) :profile
              true :home
          :examples $ []
          :schema $ quote $ Fn String (-> Tag)
        'route-tag->str $ %{} 'CodeEntry (:doc "|Format known route Tag without reflection.")
          :code $ quote $ defn route-tag->str (t)
            cond
                = t :home
                , |home
              (= t :article) |article
              (= t :profile) |profile
              true |home
          :examples $ []
          :schema $ quote $ Fn Tag (-> String)
        'twig-article-full $ %{} 'CodeEntry
          :doc "|Encode full ArticleRecord including :paragraphs."
          :code $ quote $ defn twig-article-full (a)
            let
                para-entries $ &map:fold-kv (:paragraphs a) ([])
                  fn (acc pid p)
                    append acc $ diff/twig-entry-str pid $ twig-paragraph p
              diff/TwigVal :map $ []
                diff/twig-entry-tag |id $ diff/TwigVal :string $ :id a
                diff/twig-entry-tag |title $ diff/TwigVal :string $ :title a
                diff/twig-entry-tag |paragraphs $ diff/TwigVal :map para-entries
          :examples $ []
          :schema $ quote $ Fn ArticleRecord (-> diff/TwigVal)
        'twig-article-members $ %{} 'CodeEntry
          :doc "|Project active members viewing the same article."
          :code $ quote $ defn twig-article-members (article-id? sessions users)
            diff/TwigVal :map $ &map:fold-kv sessions ([])
              fn (acc sid sess)
                let
                    r $ :router sess
                  if
                    not= (:name r) :article
                    , acc $ let
                        same-art? $ match article-id?
                          (:none)
                            match (:article-id sess)
                              (:none) true
                              (:some _) false
                          (:some aid)
                            match (:article-id sess)
                              (:none) false
                              (:some sid-aid) (&= aid sid-aid)
                      if (not same-art?) acc $ let
                          uname? $ match (:user-id sess)
                            (:none) None
                            (:some uid) (resolve-user-name users uid)
                        append acc $ diff/twig-entry-num sid $ diff/twig-opt-str uname?
          :examples $ []
          :schema $ quote $ Fn (Option String) (Map Number TabletwoSession) (Map String cr/UserRecord) (-> diff/TwigVal)
        'twig-article-summary $ %{} 'CodeEntry
          :doc "|Encode ArticleRecord without :paragraphs for :home article list."
          :code $ quote $ defn twig-article-summary (a)
            diff/TwigVal :map $ []
              diff/twig-entry-tag |id $ diff/TwigVal :string $ :id a
              diff/twig-entry-tag |title $ diff/TwigVal :string $ :title a
          :examples $ []
          :schema $ quote $ Fn ArticleRecord (-> diff/TwigVal)
        'twig-articles-map $ %{} 'CodeEntry (:doc "|Encode Map String ArticleRecord summary list.")
          :code $ quote $ defn twig-articles-map (articles)
            diff/TwigVal :map $ &map:fold-kv articles ([])
              fn (acc aid a)
                append acc $ diff/twig-entry-str aid $ twig-article-summary a
          :examples $ []
          :schema $ quote $ Fn (Map String ArticleRecord) (-> diff/TwigVal)
        'twig-authed-router $ %{} 'CodeEntry
          :doc "|Project authenticated RouterState TwigVal including route :data."
          :code $ quote $ defn twig-authed-router (db sess)
            let
                r $ :router sess
              diff/TwigVal :map $ []
                diff/twig-entry-tag |name $ diff/TwigVal :tag $ route-tag->str (:name r)
                diff/twig-entry-tag |title $ diff/twig-opt-str $ :title r
                diff/twig-entry-tag |data $ twig-authed-router-data db sess
          :examples $ []
          :schema $ quote $ Fn TabletwoDb TabletwoSession (-> diff/TwigVal)
        'twig-authed-router-data $ %{} 'CodeEntry
          :doc "|Project route-specific TwigVal :data for an authenticated Tabletwo session."
          :code $ quote $ defn twig-authed-router-data (db sess)
            let
                r $ :router sess
                rname $ :name r
                sessions $ :sessions db
                users $ :users db
              cond
                  = rname :home
                  diff/TwigVal :map $ []
                    diff/twig-entry-tag |articles $ twig-articles-map $ :articles db
                    diff/twig-entry-tag |focuses $ twig-focuses-map :article-id sessions users
                (= rname :article)
                  let
                      aid? $ :article-id sess
                      article-twig $ match aid?
                        (:none)
                          diff/TwigVal :map $ []
                        (:some aid)
                          match
                            &map:get (:articles db) aid
                            (:none)
                              diff/TwigVal :map $ []
                            (:some art) (twig-article-full art)
                    diff/TwigVal :map $ [] (diff/twig-entry-tag |article article-twig)
                      diff/twig-entry-tag |paragraph-id $ diff/twig-opt-str $ :paragraph-id sess
                      diff/twig-entry-tag |focuses $ twig-focuses-map :paragraph-id sessions users
                      diff/twig-entry-tag |members $ twig-article-members aid? sessions users
                (= rname :profile)
                  cr/twig-profile-map $ project-profile-members sessions users
                true $ diff/TwigVal :map $ []
          :examples $ []
          :schema $ quote $ Fn TabletwoDb TabletwoSession (-> diff/TwigVal)
        'twig-focus-entry $ %{} 'CodeEntry (:doc "|Encode a single focus badge TwigVal.")
          :code $ quote $ defn twig-focus-entry (item-id uname? sid)
            diff/TwigVal :map $ []
              diff/twig-entry-tag |id $ diff/TwigVal :string item-id
              diff/twig-entry-tag |name $ diff/twig-opt-str uname?
              diff/twig-entry-tag |sid $ diff/TwigVal :number sid
          :examples $ []
          :schema $ quote $ Fn String (Option String) Number (-> diff/TwigVal)
        'twig-focuses-map $ %{} 'CodeEntry
          :doc "|Group active editor sessions by :article-id or :paragraph-id into TwigVal."
          :code $ quote $ defn twig-focuses-map (focus-field sessions users)
            let
                empty-acc $ assert-type ({})
                  Map String $ List diff/TwigVal
                empty-list $ assert-type ([]) (List diff/TwigVal)
                grouped $ &map:fold-kv sessions empty-acc $ fn (acc sid sess)
                  let
                      r $ :router sess
                    if
                      not= (:name r) :article
                      , acc $ match (:user-id sess)
                        (:none) acc
                        (:some uid)
                          let
                              item? $ if (= focus-field :article-id) (:article-id sess) (:paragraph-id sess)
                            match item?
                              (:none) acc
                              (:some item-id)
                                let
                                    uname? $ resolve-user-name users uid
                                    entry $ twig-focus-entry item-id uname? sid
                                    prev-list $ .unwrap-or (&map:get acc item-id) empty-list
                                  assoc acc item-id $ append prev-list entry
              diff/TwigVal :map $ &map:fold-kv grouped ([])
                fn (acc item-id items)
                  append acc $ diff/twig-entry-str item-id $ diff/TwigVal :list items
          :examples $ []
          :schema $ quote $ Fn Tag (Map Number TabletwoSession) (Map String cr/UserRecord) (-> diff/TwigVal)
        'twig-paragraph $ %{} 'CodeEntry (:doc "|Encode ParagraphRecord into TwigVal.")
          :code $ quote $ defn twig-paragraph (p)
            diff/TwigVal :map $ []
              diff/twig-entry-tag |id $ diff/TwigVal :string $ :id p
              diff/twig-entry-tag |content $ diff/TwigVal :string $ :content p
              diff/twig-entry-tag |time $ diff/TwigVal :number $ :time p
          :examples $ []
          :schema $ quote $ Fn ParagraphRecord (-> diff/TwigVal)
        'twig-session $ %{} 'CodeEntry (:doc "|Encode TabletwoSession into TwigVal.")
          :code $ quote $ defn twig-session (s)
            diff/TwigVal :map $ []
              diff/twig-entry-tag |id $ diff/TwigVal :number $ :id s
              diff/twig-entry-tag |user-id $ diff/twig-opt-str $ :user-id s
              diff/twig-entry-tag |nickname $ diff/twig-opt-str $ :nickname s
              diff/twig-entry-tag |router $ cr/twig-router-state (:router s)
                route-tag->str $ :name $ :router s
              diff/twig-entry-tag |messages $ cr/twig-messages-map $ :messages s
              diff/twig-entry-tag |article-id $ diff/twig-opt-str $ :article-id s
              diff/twig-entry-tag |paragraph-id $ diff/twig-opt-str $ :paragraph-id s
          :examples $ []
          :schema $ quote $ Fn TabletwoSession (-> diff/TwigVal)
        'update-session-in-db $ %{} 'CodeEntry
          :doc "|Replace session at sid in TabletwoDb preserving other slices."
          :code $ quote $ defn update-session-in-db (db sid next-sess dirty)
            let
                next-db $ TabletwoDb :sessions
                  assoc (:sessions db) sid next-sess
                  , :users (:users db) :articles $ :articles db
              ApplyOutcome :db next-db :dirty dirty
          :examples $ []
          :schema $ quote $ Fn TabletwoDb Number TabletwoSession Bool (-> ApplyOutcome)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.wasi-model
          :require (calcit.std.cirru-edn :as edn)
            calcit.std.pure :refer $ md5 hex-color-from-seed
            cumulo-reel.core :as reel
            cumulo-reel.realtime :as cr
            recollect.edn-diff :as diff
            bisection-key.util :as bkey
    'app.wasi-server $ %{} 'FileEntry
      :defs $ {}
        '*client-caches $ %{} 'CodeEntry (:doc "|Per-session cached TwigVal projections.")
          :code $ quote $ defref *client-caches
            assert-type ({}) (Map Number edn-diff/TwigVal)
          :examples $ []
          :schema $ quote $ Ref (Map Number edn-diff/TwigVal)
        '*reel $ %{} 'CodeEntry (:doc "|Closed typed Cumulo reel state.")
          :code $ quote $ defref *reel
            assert-type
              reel/init-typed-reel $ model/empty-db
              reel/TypedReelState model/TabletwoDb model/WireOp Number String
          :examples $ []
          :schema $ quote $ Ref (reel/TypedReelState model/TabletwoDb model/WireOp Number String)
        'SyncAcc $ %{} 'CodeEntry
          :doc "|Pure accumulator holding updated session TwigVal caches and outbound patch frames."
          :code $ quote $ defstruct SyncAcc
            :caches $ Map Number edn-diff/TwigVal
            :frames $ List rt/OutboundFrame
          :examples $ []
          :schema $ quote StructDef
        'export-snapshot $ %{} 'CodeEntry
          :doc "|Serialize persisted Tabletwo database to storage.cirru Cirru EDN."
          :code $ quote $ defwasm-export export-snapshot ()
            model/fmt-db-snapshot $ :db @*reel
          :examples $ []
          :schema $ quote $ Fn (-> String) (:features :state)
        'init-state $ %{} 'CodeEntry
          :doc "|Initialize or restore server state from storage.cirru Cirru EDN."
          :code $ quote $ defwasm-export init-state (snapshot-edn)
            match (model/parse-db-snapshot snapshot-edn)
              (:err msg)
                Result :err $ rt/EngineError :invalid-snapshot msg
              (:ok next-db)
                do
                  reset! *reel $ assert-type (reel/init-typed-reel next-db) (reel/TypedReelState model/TabletwoDb model/WireOp Number String)
                  reset! *client-caches $ {}
                  Result :ok &unit
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result Unit rt/EngineError
            :features :state
        'main! $ %{} 'CodeEntry
          :doc "|Entry stub for native calcit check/test compatibility."
          :code $ quote $ defn main! () &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit)
        'on-connect $ %{} 'CodeEntry (:doc "|Handle a newly connected WebSocket session sid.")
          :code $ quote $ defwasm-export on-connect (sid now-ms)
            let
                sid-num $ &+ sid 0
                now-num $ &+ now-ms 0
                r @*reel
                outcome $ model/apply-connect (:db r) sid-num
                next-reel $ reel/TypedReelState :base (:base r) :db (:db outcome) :records (:records r) :merged? $ :merged? r
              reset! *reel next-reel
              let
                  frames $ sync-all-sessions! now-num
                Result :ok $ rt/StepResult :frames frames :dirty false :reel-length $ rt/to-u32
                  &list:count $ :records next-reel
          :examples $ []
          :schema $ quote $ Fn UInt32 UInt64
            -> $ Result rt/StepResult rt/EngineError
            :features :state
        'on-disconnect $ %{} 'CodeEntry
          :doc "|Handle WebSocket disconnect and notify interested sessions."
          :code $ quote $ defwasm-export on-disconnect (sid now-ms)
            let
                sid-num $ &+ sid 0
                now-num $ &+ now-ms 0
                r @*reel
                outcome $ model/apply-disconnect (:db r) sid-num
                next-reel $ reel/TypedReelState :base (:base r) :db (:db outcome) :records (:records r) :merged? $ :merged? r
              reset! *reel next-reel
              swap! *client-caches dissoc sid-num
              let
                  frames $ sync-all-sessions! now-num
                Result :ok $ rt/StepResult :frames frames :dirty false :reel-length $ rt/to-u32
                  &list:count $ :records next-reel
          :examples $ []
          :schema $ quote $ Fn UInt32 UInt64
            -> $ Result rt/StepResult rt/EngineError
            :features :state
        'on-message $ %{} 'CodeEntry
          :doc "|Decode and apply one Tabletwo ws-edn client message."
          :code $ quote $ defwasm-export on-message (sid payload op-id now-ms)
            let
                sid-num $ &+ sid 0
                now-num $ &+ now-ms 0
              match (model/parse-reel-op payload)
                (:err msg)
                  Result :err $ rt/classify-wire-error msg
                (:ok action)
                  let
                      prev-reel @*reel
                      dirty $ model/reel-op-mutates-users? (:db prev-reel) action sid-num
                      next-reel $ reel/reel-reducer-pure prev-reel model/apply-wire-op-db action sid-num op-id now-num true
                    reset! *reel next-reel
                    let
                        frames $ sync-all-sessions! now-num
                      Result :ok $ rt/StepResult :frames frames :dirty dirty :reel-length $ rt/to-u32
                        &list:count $ :records next-reel
          :examples $ []
          :schema $ quote $ Fn UInt32 String String UInt64
            -> $ Result rt/StepResult rt/EngineError
            :features :state
          :tests $ [] $ %{} 'TestEntry (:name |realtime-session-lifecycle)
            :code $ quote $ do (init-state |)
              let
                  c1 $ .unwrap $ on-connect (rt/to-u32 1) (rt/to-u64 1000)
                  f1 $ &list:nth (:frames c1) 0
                assert= 1 $ &list:count $ :frames c1
                assert= true $ &>=
                  &str:find-index (:payload f1) "|(:kind :patch)"
                  , 0
              let
                  r2 $ .unwrap $ on-message (rt/to-u32 1) "|{} (:kind :op) (:op :user/sign-up) (:data ([] |wasi-user |pw123))" |op-1 (rt/to-u64 1001)
                assert= true $ :dirty r2
                assert= 1 $ &list:count $ :frames r2
              let
                  r3 $ .unwrap $ on-message (rt/to-u32 1) "|{} (:kind :op) (:op :article/create) (:data |HelloTable)" |op-2 (rt/to-u64 1002)
                  snap $ export-snapshot
                assert= true $ :dirty r3
                assert= true $ &>= (&str:find-index snap |HelloTable) 0
              init-state |
            :tags $ #{} :wasi-server
        'reload! $ %{} 'CodeEntry (:doc "|Reload hook stub.")
          :code $ quote $ defn reload! () &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit)
        'sync-all-sessions! $ %{} 'CodeEntry
          :doc "|Compute incremental Tabletwo patch maps for all active sessions."
          :code $ quote $ defn sync-all-sessions! (now-ms)
            let
                r @*reel
                db $ :db r
                rlen $ &list:count $ :records r
                caches @*client-caches
                init-acc $ SyncAcc :caches caches :frames $ []
                next-state $ &map:fold-kv (:sessions db) init-acc $ fn (acc sid sess)
                  let
                      next-view $ model/project-client-twig db sess rlen now-ms
                      prev? $ &map:get caches sid
                      patch? $ model/format-patch-map-frame prev? next-view
                    match patch?
                      (:none) acc
                      (:some payload)
                        let
                            next-caches $ assoc (:caches acc) sid next-view
                            next-frames $ append (:frames acc)
                              rt/OutboundFrame :sid (rt/to-u32 sid) :payload payload
                          SyncAcc :caches next-caches :frames next-frames
              reset! *client-caches $ :caches next-state
              :frames next-state
          :examples $ []
          :schema $ quote $ Fn Number
            -> $ List rt/OutboundFrame
            :features :state
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.wasi-server
          :require (app.wasi-model :as model) (cumulo-reel.core :as reel) (recollect.edn-diff :as edn-diff) (wss.realtime :as rt)
