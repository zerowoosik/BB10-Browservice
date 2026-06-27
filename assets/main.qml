import bb.cascades 1.4

Page {
    id: page

    shortcuts: [
        DeviceShortcut {
            type: DeviceShortcuts.BackTap
            enabled: mainMenuDialog.opened || settingsMenuDialog.opened || serverSettingsDialog.opened || page.chromeMode === "expanded" || page.chromeMode === "editing" || page.chromeMode === "korean" || page.chromeMode === "collapsed"

            onTriggered: {
                if (serverSettingsDialog.opened) {
                    page.closeServerSettings();
                } else if (settingsMenuDialog.opened) {
                    page.closeSettingsMenu();
                } else if (mainMenuDialog.opened) {
                    page.closeMainMenu();
                } else if (page.chromeMode === "expanded") {
                    page.collapseTopChrome();
                } else if (page.chromeMode === "editing") {
                    page.handleAddressBackRequest();
                } else if (page.chromeMode === "korean") {
                    page.handleKoreanBackRequest();
                } else if (page.chromeMode === "collapsed") {
                    page.goBackInBrowservice();
                }
            }
        },
        DeviceShortcut {
            type: DeviceShortcuts.MenuTap
            enabled: !settingsMenuDialog.opened && !serverSettingsDialog.opened && page.chromeMode !== "editing" && page.chromeMode !== "korean"

            onTriggered: {
                if (mainMenuDialog.opened) {
                    page.closeMainMenu();
                } else {
                    page.openMainMenu();
                }
            }
        },
        DeviceShortcut {
            type: DeviceShortcuts.MenuLongPress
            enabled: !mainMenuDialog.opened && !settingsMenuDialog.opened && !serverSettingsDialog.opened && page.chromeMode !== "editing" && page.chromeMode !== "korean"

            onTriggered: {
                page.openKoreanInputPanel();
            }
        }
    ]

    attachedObjects: [
        Dialog {
            id: mainMenuDialog

            onOpenedChanged: {
                if (opened) {
                    page.mainMenuClosing = false;
                    page.menuView = "main";
                    page.menuSelectedIndex = 0;
                    menuPanel.translationX = menuPanel.preferredWidth;
                    menuPanelOpen.play();
                    menuServerSettingsRow.requestFocus();
                }
            }

            Container {
                preferredWidth: 720
                preferredHeight: 720
                background: Color.create("#55000000")

                layout: DockLayout {
                }

                shortcuts: [
                    DeviceShortcut {
                        type: DeviceShortcuts.BackTap
                        enabled: mainMenuDialog.opened

                        onTriggered: {
                            page.closeMainMenu();
                        }
                    }
                ]

                Container {
                    id: menuPanel

                    horizontalAlignment: HorizontalAlignment.Right
                    verticalAlignment: VerticalAlignment.Fill
                    preferredWidth: 340
                    preferredHeight: 720
                    background: Color.create("#050505")

                    layout: StackLayout {
                        orientation: LayoutOrientation.TopToBottom
                    }

                    shortcuts: [
                        DeviceShortcut {
                            type: DeviceShortcuts.BackTap
                            enabled: mainMenuDialog.opened

                            onTriggered: {
                                page.closeMainMenu();
                            }
                        }
                    ]

                    animations: [
                        TranslateTransition {
                            id: menuPanelOpen
                            toX: 0
                            duration: 180
                        },
                        TranslateTransition {
                            id: menuPanelClose
                            toX: menuPanel.preferredWidth
                            duration: 160

                            onEnded: {
                                if (page.mainMenuClosing) {
                                    page.mainMenuClosing = false;
                                    mainMenuDialog.close();
                                }
                            }
                        }
                    ]

                    Container {
                        id: menuServerSettingsRow

                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredWidth: Infinity
                        visible: page.menuView === "main"
                        preferredHeight: page.menuView === "main" ? 78 : 0
                        leftPadding: 18
                        rightPadding: 18
                        background: (page.menuSelectedIndex === 0 || focused) ? Color.create("#0086b3") : Color.create("#050505")
                        focusPolicy: FocusPolicy.KeyAndTouch
                        navigation.down: menuCloseRow
                        navigation.downAllowed: false
                        navigation.upAllowed: false
                        navigation.focusPolicy: NavigationFocusPolicy.Focusable

                        layout: StackLayout {
                            orientation: LayoutOrientation.LeftToRight
                        }

                        Label {
                            visible: false
                            text: qsTr("서버설정") + Retranslate.onLocaleOrLanguageChanged
                            verticalAlignment: VerticalAlignment.Center
                            textStyle.base: SystemDefaults.TextStyles.PrimaryText
                            textStyle.color: (page.menuSelectedIndex === 0 || menuServerSettingsRow.focused) ? Color.White : Color.Black
                        }

                        ImageView {
                            imageSource: "asset:///ic_settings.png"
                            preferredWidth: 46
                            preferredHeight: 46
                            verticalAlignment: VerticalAlignment.Center
                            scalingMethod: ScalingMethod.AspectFit
                        }

                        Label {
                            text: qsTr("\uC124\uC815") + Retranslate.onLocaleOrLanguageChanged
                            verticalAlignment: VerticalAlignment.Center
                            layoutProperties: StackLayoutProperties {
                                spaceQuota: 1
                            }
                            textStyle.base: SystemDefaults.TextStyles.PrimaryText
                            textStyle.color: Color.White
                        }

                        onTouchEnter: {
                            page.focusMainMenuItem(0);
                        }

                        onFocusedChanged: {
                            if (focused) {
                                page.menuSelectedIndex = 0;
                            }
                        }

                        onTouch: {
                            page.focusMainMenuItem(0);
                            if (event.touchType === TouchType.Up) {
                                page.openSettingsMenu();
                            }
                        }

                        keyListeners: [
                            KeyListener {
                                onKeyPressed: {
                                    page.handleMainMenuNavigationKey(event.key);
                                }

                                onKeyReleased: {
                                    page.handleMainMenuKey(event.key);
                                }
                            }
                        ]

                        shortcuts: [
                            DeviceShortcut {
                                type: DeviceShortcuts.BackTap
                                enabled: mainMenuDialog.opened

                                onTriggered: {
                                    page.closeMainMenu();
                                }
                            }
                        ]

                        gestureHandlers: [
                            TapHandler {
                                onTapped: {
                                    page.openSettingsMenu();
                                }
                            }
                        ]
                    }

                    Container {
                        id: menuCloseRow

                        visible: false
                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredWidth: Infinity
                        preferredHeight: 0
                        leftPadding: 18
                        rightPadding: 18
                        background: (page.menuSelectedIndex === 1 || focused) ? Color.create("#0086b3") : Color.create("#f5f5f5")
                        focusPolicy: FocusPolicy.KeyAndTouch
                        navigation.up: menuServerSettingsRow
                        navigation.upAllowed: true
                        navigation.downAllowed: false
                        navigation.focusPolicy: NavigationFocusPolicy.Focusable

                        layout: DockLayout {
                        }

                        Label {
                            text: qsTr("닫기") + Retranslate.onLocaleOrLanguageChanged
                            verticalAlignment: VerticalAlignment.Center
                            textStyle.base: SystemDefaults.TextStyles.PrimaryText
                            textStyle.color: (page.menuSelectedIndex === 1 || menuCloseRow.focused) ? Color.White : Color.Black
                        }

                        onTouchEnter: {
                            page.focusMainMenuItem(1);
                        }

                        onFocusedChanged: {
                            if (focused) {
                                page.menuSelectedIndex = 1;
                            }
                        }

                        onTouch: {
                            page.focusMainMenuItem(1);
                            if (event.touchType === TouchType.Up) {
                                page.closeMainMenu();
                            }
                        }

                        keyListeners: [
                            KeyListener {
                                onKeyPressed: {
                                    page.handleMainMenuNavigationKey(event.key);
                                }

                                onKeyReleased: {
                                    page.handleMainMenuKey(event.key);
                                }
                            }
                        ]

                        shortcuts: [
                            DeviceShortcut {
                                type: DeviceShortcuts.BackTap
                                enabled: mainMenuDialog.opened

                                onTriggered: {
                                    page.closeMainMenu();
                                }
                            }
                        ]

                        gestureHandlers: [
                            TapHandler {
                                onTapped: {
                                    page.closeMainMenu();
                                }
                            }
                        ]
                    }

                    Container {
                        id: inlineSettingsList

                        horizontalAlignment: HorizontalAlignment.Fill
                        visible: page.menuView === "settings"
                        preferredHeight: page.menuView === "settings" ? 720 : 0

                        layout: StackLayout {
                            orientation: LayoutOrientation.TopToBottom
                        }

                        shortcuts: [
                            DeviceShortcut {
                                type: DeviceShortcuts.BackTap
                                enabled: mainMenuDialog.opened && page.menuView === "settings"

                                onTriggered: {
                                    page.closeMainMenu();
                                }
                            }
                        ]

                        Container {
                            horizontalAlignment: HorizontalAlignment.Fill
                            preferredHeight: 70
                            leftPadding: 22
                            rightPadding: 18
                            background: Color.create("#050505")

                            layout: DockLayout {
                            }

                            Label {
                                text: qsTr("\uC124\uC815") + Retranslate.onLocaleOrLanguageChanged
                                verticalAlignment: VerticalAlignment.Center
                                textStyle.base: SystemDefaults.TextStyles.TitleText
                                textStyle.color: Color.White
                            }
                        }

                        Container {
                            horizontalAlignment: HorizontalAlignment.Fill
                            preferredHeight: 1
                            background: Color.create("#252525")
                        }

                        Container {
                            id: inlineSettingsServerRow
                            horizontalAlignment: HorizontalAlignment.Fill
                            preferredWidth: Infinity
                            preferredHeight: 92
                            leftPadding: 22
                            rightPadding: 18
                            background: (page.settingsSelectedIndex === 0 || focused) ? Color.create("#0086b3") : Color.create("#050505")
                            focusPolicy: FocusPolicy.KeyAndTouch
                            navigation.down: inlineSettingsGeneralRow
                            navigation.downAllowed: true
                            navigation.upAllowed: false
                            navigation.focusPolicy: NavigationFocusPolicy.Focusable

                            layout: StackLayout {
                                orientation: LayoutOrientation.TopToBottom
                            }

                            Label {
                                text: qsTr("\uC11C\uBC84\uC124\uC815") + Retranslate.onLocaleOrLanguageChanged
                                textStyle.base: SystemDefaults.TextStyles.PrimaryText
                                textStyle.color: Color.White
                            }

                            Label {
                                text: page.defaultUrl
                                multiline: false
                                textStyle.base: SystemDefaults.TextStyles.SmallText
                                textStyle.color: (page.settingsSelectedIndex === 0 || inlineSettingsServerRow.focused) ? Color.create("#dff7ff") : Color.create("#8f8f8f")
                            }

                            onTouchEnter: {
                                page.focusSettingsMenuItem(0);
                            }

                            onFocusedChanged: {
                                if (focused) {
                                    page.settingsSelectedIndex = 0;
                                }
                            }

                            onTouch: {
                                page.focusSettingsMenuItem(0);
                                if (event.touchType === TouchType.Up) {
                                    page.openServerSettings();
                                }
                            }

                            keyListeners: [
                                KeyListener {
                                    onKeyPressed: {
                                        page.handleSettingsMenuNavigationKey(event.key);
                                    }

                                    onKeyReleased: {
                                        page.handleSettingsMenuKey(event.key);
                                    }
                                }
                            ]

                            shortcuts: [
                                DeviceShortcut {
                                    type: DeviceShortcuts.BackTap
                                    enabled: mainMenuDialog.opened

                                    onTriggered: {
                                        page.closeMainMenu();
                                    }
                                }
                            ]

                            gestureHandlers: [
                                TapHandler {
                                    onTapped: {
                                        page.openServerSettings();
                                    }
                                }
                            ]
                        }

                        Container {
                            id: inlineSettingsGeneralRow
                            horizontalAlignment: HorizontalAlignment.Fill
                            preferredWidth: Infinity
                            preferredHeight: 76
                            leftPadding: 22
                            rightPadding: 18
                            background: (page.settingsSelectedIndex === 1 || focused) ? Color.create("#0086b3") : Color.create("#050505")
                            focusPolicy: FocusPolicy.KeyAndTouch
                            navigation.up: inlineSettingsServerRow
                            navigation.down: inlineSettingsPrivacyRow
                            navigation.upAllowed: true
                            navigation.downAllowed: true
                            navigation.focusPolicy: NavigationFocusPolicy.Focusable

                            layout: DockLayout {
                            }

                            Label {
                                text: qsTr("\uC77C\uBC18") + Retranslate.onLocaleOrLanguageChanged
                                verticalAlignment: VerticalAlignment.Center
                                textStyle.base: SystemDefaults.TextStyles.PrimaryText
                                textStyle.color: Color.White
                            }

                            onTouchEnter: {
                                page.focusSettingsMenuItem(1);
                            }

                            onFocusedChanged: {
                                if (focused) {
                                    page.settingsSelectedIndex = 1;
                                }
                            }

                            keyListeners: [
                                KeyListener {
                                    onKeyPressed: {
                                        page.handleSettingsMenuNavigationKey(event.key);
                                    }

                                    onKeyReleased: {
                                        page.handleSettingsMenuKey(event.key);
                                    }
                                }
                            ]
                        }

                        Container {
                            id: inlineSettingsPrivacyRow
                            horizontalAlignment: HorizontalAlignment.Fill
                            preferredWidth: Infinity
                            preferredHeight: 76
                            leftPadding: 22
                            rightPadding: 18
                            background: (page.settingsSelectedIndex === 2 || focused) ? Color.create("#0086b3") : Color.create("#050505")
                            focusPolicy: FocusPolicy.KeyAndTouch
                            navigation.up: inlineSettingsGeneralRow
                            navigation.down: inlineSettingsPermissionsRow
                            navigation.upAllowed: true
                            navigation.downAllowed: true
                            navigation.focusPolicy: NavigationFocusPolicy.Focusable

                            layout: DockLayout {
                            }

                            Label {
                                text: qsTr("\uAC1C\uC778\uC815\uBCF4 \uBC0F \uBCF4\uC548") + Retranslate.onLocaleOrLanguageChanged
                                verticalAlignment: VerticalAlignment.Center
                                textStyle.base: SystemDefaults.TextStyles.PrimaryText
                                textStyle.color: Color.White
                            }

                            onTouchEnter: {
                                page.focusSettingsMenuItem(2);
                            }

                            onFocusedChanged: {
                                if (focused) {
                                    page.settingsSelectedIndex = 2;
                                }
                            }

                            keyListeners: [
                                KeyListener {
                                    onKeyPressed: {
                                        page.handleSettingsMenuNavigationKey(event.key);
                                    }

                                    onKeyReleased: {
                                        page.handleSettingsMenuKey(event.key);
                                    }
                                }
                            ]
                        }

                        Container {
                            id: inlineSettingsPermissionsRow
                            horizontalAlignment: HorizontalAlignment.Fill
                            preferredWidth: Infinity
                            preferredHeight: 76
                            leftPadding: 22
                            rightPadding: 18
                            background: (page.settingsSelectedIndex === 3 || focused) ? Color.create("#0086b3") : Color.create("#050505")
                            focusPolicy: FocusPolicy.KeyAndTouch
                            navigation.up: inlineSettingsPrivacyRow
                            navigation.down: inlineSettingsDeveloperRow
                            navigation.upAllowed: true
                            navigation.downAllowed: true
                            navigation.focusPolicy: NavigationFocusPolicy.Focusable

                            layout: DockLayout {
                            }

                            Label {
                                text: qsTr("\uC0AC\uC774\uD2B8 \uAD8C\uD55C") + Retranslate.onLocaleOrLanguageChanged
                                verticalAlignment: VerticalAlignment.Center
                                textStyle.base: SystemDefaults.TextStyles.PrimaryText
                                textStyle.color: Color.White
                            }

                            onTouchEnter: {
                                page.focusSettingsMenuItem(3);
                            }

                            onFocusedChanged: {
                                if (focused) {
                                    page.settingsSelectedIndex = 3;
                                }
                            }

                            keyListeners: [
                                KeyListener {
                                    onKeyPressed: {
                                        page.handleSettingsMenuNavigationKey(event.key);
                                    }

                                    onKeyReleased: {
                                        page.handleSettingsMenuKey(event.key);
                                    }
                                }
                            ]
                        }

                        Container {
                            id: inlineSettingsDeveloperRow
                            horizontalAlignment: HorizontalAlignment.Fill
                            preferredWidth: Infinity
                            preferredHeight: 76
                            leftPadding: 22
                            rightPadding: 18
                            background: (page.settingsSelectedIndex === 4 || focused) ? Color.create("#0086b3") : Color.create("#050505")
                            focusPolicy: FocusPolicy.KeyAndTouch
                            navigation.up: inlineSettingsPermissionsRow
                            navigation.down: inlineSettingsAboutRow
                            navigation.upAllowed: true
                            navigation.downAllowed: true
                            navigation.focusPolicy: NavigationFocusPolicy.Focusable

                            layout: DockLayout {
                            }

                            Label {
                                text: qsTr("\uAC1C\uBC1C\uC790 \uB3C4\uAD6C") + Retranslate.onLocaleOrLanguageChanged
                                verticalAlignment: VerticalAlignment.Center
                                textStyle.base: SystemDefaults.TextStyles.PrimaryText
                                textStyle.color: Color.White
                            }

                            onTouchEnter: {
                                page.focusSettingsMenuItem(4);
                            }

                            onFocusedChanged: {
                                if (focused) {
                                    page.settingsSelectedIndex = 4;
                                }
                            }

                            keyListeners: [
                                KeyListener {
                                    onKeyPressed: {
                                        page.handleSettingsMenuNavigationKey(event.key);
                                    }

                                    onKeyReleased: {
                                        page.handleSettingsMenuKey(event.key);
                                    }
                                }
                            ]
                        }

                        Container {
                            id: inlineSettingsAboutRow
                            horizontalAlignment: HorizontalAlignment.Fill
                            preferredWidth: Infinity
                            preferredHeight: 76
                            leftPadding: 22
                            rightPadding: 18
                            background: (page.settingsSelectedIndex === 5 || focused) ? Color.create("#0086b3") : Color.create("#050505")
                            focusPolicy: FocusPolicy.KeyAndTouch
                            navigation.up: inlineSettingsDeveloperRow
                            navigation.upAllowed: true
                            navigation.downAllowed: false
                            navigation.focusPolicy: NavigationFocusPolicy.Focusable

                            layout: DockLayout {
                            }

                            Label {
                                text: qsTr("\uBE0C\uB77C\uC6B0\uC800 \uC815\uBCF4") + Retranslate.onLocaleOrLanguageChanged
                                verticalAlignment: VerticalAlignment.Center
                                textStyle.base: SystemDefaults.TextStyles.PrimaryText
                                textStyle.color: Color.White
                            }

                            onTouchEnter: {
                                page.focusSettingsMenuItem(5);
                            }

                            onFocusedChanged: {
                                if (focused) {
                                    page.settingsSelectedIndex = 5;
                                }
                            }

                            keyListeners: [
                                KeyListener {
                                    onKeyPressed: {
                                        page.handleSettingsMenuNavigationKey(event.key);
                                    }

                                    onKeyReleased: {
                                        page.handleSettingsMenuKey(event.key);
                                    }
                                }
                            ]
                        }
                    }

                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        layoutProperties: StackLayoutProperties {
                            spaceQuota: 1
                        }
                    }
                }
            }
        },
        Dialog {
            id: settingsMenuDialog

            onOpenedChanged: {
                if (opened) {
                    page.settingsMenuClosing = false;
                    page.settingsSelectedIndex = 0;
                    settingsPanel.translationX = settingsPanel.preferredWidth;
                    settingsPanelOpen.play();
                    settingsServerRow.requestFocus();
                }
            }

            Container {
                preferredWidth: 720
                preferredHeight: 720
                background: Color.create("#000000")

                layout: DockLayout {
                }

                shortcuts: [
                    DeviceShortcut {
                        type: DeviceShortcuts.BackTap
                        enabled: settingsMenuDialog.opened

                        onTriggered: {
                            page.closeSettingsMenu();
                        }
                    }
                ]

                Container {
                    id: settingsPanel

                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                    preferredWidth: 720
                    preferredHeight: 720
                    background: Color.create("#050505")

                    layout: StackLayout {
                        orientation: LayoutOrientation.TopToBottom
                    }

                    animations: [
                        TranslateTransition {
                            id: settingsPanelOpen
                            toX: 0
                            duration: 180
                        },
                        TranslateTransition {
                            id: settingsPanelClose
                            toX: settingsPanel.preferredWidth
                            duration: 160

                            onEnded: {
                                if (page.settingsMenuClosing) {
                                    page.settingsMenuClosing = false;
                                    settingsMenuDialog.close();
                                }
                            }
                        }
                    ]

                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredHeight: 60
                        leftPadding: 22
                        rightPadding: 18
                        background: Color.create("#050505")

                        layout: DockLayout {
                        }

                        Label {
                            text: qsTr("\uC124\uC815") + Retranslate.onLocaleOrLanguageChanged
                            verticalAlignment: VerticalAlignment.Center
                            textStyle.base: SystemDefaults.TextStyles.TitleText
                            textStyle.color: Color.White
                        }
                    }

                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredHeight: 1
                        background: Color.create("#252525")
                    }

                    Container {
                        id: settingsServerRow
                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredWidth: Infinity
                        preferredHeight: 54
                        leftPadding: 22
                        rightPadding: 18
                        background: (page.settingsSelectedIndex === 0 || focused) ? Color.create("#0086b3") : Color.create("#050505")
                        focusPolicy: FocusPolicy.KeyAndTouch
                        navigation.downAllowed: false
                        navigation.upAllowed: false
                        navigation.focusPolicy: NavigationFocusPolicy.Focusable

                        layout: DockLayout {
                        }

                        Container {
                            horizontalAlignment: HorizontalAlignment.Fill
                            verticalAlignment: VerticalAlignment.Center

                            layout: StackLayout {
                                orientation: LayoutOrientation.TopToBottom
                            }

                            Label {
                                preferredHeight: 20
                                text: qsTr("\uC11C\uBC84\uC124\uC815") + Retranslate.onLocaleOrLanguageChanged
                                textStyle.base: SystemDefaults.TextStyles.PrimaryText
                                textStyle.color: Color.White
                            }

                            Label {
                                preferredHeight: 16
                                translationY: -14
                                text: page.defaultUrl
                                multiline: false
                                textStyle.base: SystemDefaults.TextStyles.SmallText
                                textStyle.color: (page.settingsSelectedIndex === 0 || settingsServerRow.focused) ? Color.create("#dff7ff") : Color.create("#8f8f8f")
                            }
                        }

                        onTouchEnter: {
                            page.focusSettingsMenuItem(0);
                        }

                        onFocusedChanged: {
                            if (focused) {
                                page.settingsSelectedIndex = 0;
                            }
                        }

                        onTouch: {
                            page.focusSettingsMenuItem(0);
                            if (event.touchType === TouchType.Up) {
                                page.openServerSettings();
                            }
                        }

                        keyListeners: [
                            KeyListener {
                                onKeyPressed: {
                                    page.handleSettingsMenuNavigationKey(event.key);
                                }

                                onKeyReleased: {
                                    page.handleSettingsMenuKey(event.key);
                                }
                            }
                        ]

                        gestureHandlers: [
                            TapHandler {
                                onTapped: {
                                    page.openServerSettings();
                                }
                            }
                        ]
                    }

                    Container {
                        id: settingsGeneralRow
                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredWidth: Infinity
                        visible: false
                        preferredHeight: 0
                        leftPadding: 22
                        rightPadding: 18
                        background: (page.settingsSelectedIndex === 1 || focused) ? Color.create("#0086b3") : Color.create("#050505")
                        focusPolicy: FocusPolicy.KeyAndTouch
                        navigation.up: settingsServerRow
                        navigation.down: settingsPrivacyRow
                        navigation.upAllowed: true
                        navigation.downAllowed: true
                        navigation.focusPolicy: NavigationFocusPolicy.Focusable

                        layout: DockLayout {
                        }

                        Label {
                            text: qsTr("\uC77C\uBC18") + Retranslate.onLocaleOrLanguageChanged
                            verticalAlignment: VerticalAlignment.Center
                            textStyle.base: SystemDefaults.TextStyles.PrimaryText
                            textStyle.color: Color.White
                        }

                        onTouchEnter: {
                            page.focusSettingsMenuItem(1);
                        }

                        onFocusedChanged: {
                            if (focused) {
                                page.settingsSelectedIndex = 1;
                            }
                        }

                        keyListeners: [
                            KeyListener {
                                onKeyPressed: {
                                    page.handleSettingsMenuNavigationKey(event.key);
                                }

                                onKeyReleased: {
                                    page.handleSettingsMenuKey(event.key);
                                }
                            }
                        ]
                    }

                    Container {
                        id: settingsPrivacyRow
                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredWidth: Infinity
                        visible: false
                        preferredHeight: 0
                        leftPadding: 22
                        rightPadding: 18
                        background: (page.settingsSelectedIndex === 2 || focused) ? Color.create("#0086b3") : Color.create("#050505")
                        focusPolicy: FocusPolicy.KeyAndTouch
                        navigation.up: settingsGeneralRow
                        navigation.down: settingsPermissionsRow
                        navigation.upAllowed: true
                        navigation.downAllowed: true
                        navigation.focusPolicy: NavigationFocusPolicy.Focusable

                        layout: DockLayout {
                        }

                        Label {
                            text: qsTr("\uAC1C\uC778\uC815\uBCF4 \uBC0F \uBCF4\uC548") + Retranslate.onLocaleOrLanguageChanged
                            verticalAlignment: VerticalAlignment.Center
                            textStyle.base: SystemDefaults.TextStyles.PrimaryText
                            textStyle.color: Color.White
                        }

                        onTouchEnter: {
                            page.focusSettingsMenuItem(2);
                        }

                        onFocusedChanged: {
                            if (focused) {
                                page.settingsSelectedIndex = 2;
                            }
                        }

                        keyListeners: [
                            KeyListener {
                                onKeyPressed: {
                                    page.handleSettingsMenuNavigationKey(event.key);
                                }

                                onKeyReleased: {
                                    page.handleSettingsMenuKey(event.key);
                                }
                            }
                        ]
                    }

                    Container {
                        id: settingsPermissionsRow
                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredWidth: Infinity
                        visible: false
                        preferredHeight: 0
                        leftPadding: 22
                        rightPadding: 18
                        background: (page.settingsSelectedIndex === 3 || focused) ? Color.create("#0086b3") : Color.create("#050505")
                        focusPolicy: FocusPolicy.KeyAndTouch
                        navigation.up: settingsPrivacyRow
                        navigation.down: settingsDeveloperRow
                        navigation.upAllowed: true
                        navigation.downAllowed: true
                        navigation.focusPolicy: NavigationFocusPolicy.Focusable

                        layout: DockLayout {
                        }

                        Label {
                            text: qsTr("\uC0AC\uC774\uD2B8 \uAD8C\uD55C") + Retranslate.onLocaleOrLanguageChanged
                            verticalAlignment: VerticalAlignment.Center
                            textStyle.base: SystemDefaults.TextStyles.PrimaryText
                            textStyle.color: Color.White
                        }

                        onTouchEnter: {
                            page.focusSettingsMenuItem(3);
                        }

                        onFocusedChanged: {
                            if (focused) {
                                page.settingsSelectedIndex = 3;
                            }
                        }

                        keyListeners: [
                            KeyListener {
                                onKeyPressed: {
                                    page.handleSettingsMenuNavigationKey(event.key);
                                }

                                onKeyReleased: {
                                    page.handleSettingsMenuKey(event.key);
                                }
                            }
                        ]
                    }

                    Container {
                        id: settingsDeveloperRow
                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredWidth: Infinity
                        visible: false
                        preferredHeight: 0
                        leftPadding: 22
                        rightPadding: 18
                        background: (page.settingsSelectedIndex === 4 || focused) ? Color.create("#0086b3") : Color.create("#050505")
                        focusPolicy: FocusPolicy.KeyAndTouch
                        navigation.up: settingsPermissionsRow
                        navigation.down: settingsAboutRow
                        navigation.upAllowed: true
                        navigation.downAllowed: true
                        navigation.focusPolicy: NavigationFocusPolicy.Focusable

                        layout: DockLayout {
                        }

                        Label {
                            text: qsTr("\uAC1C\uBC1C\uC790 \uB3C4\uAD6C") + Retranslate.onLocaleOrLanguageChanged
                            verticalAlignment: VerticalAlignment.Center
                            textStyle.base: SystemDefaults.TextStyles.PrimaryText
                            textStyle.color: Color.White
                        }

                        onTouchEnter: {
                            page.focusSettingsMenuItem(4);
                        }

                        onFocusedChanged: {
                            if (focused) {
                                page.settingsSelectedIndex = 4;
                            }
                        }

                        keyListeners: [
                            KeyListener {
                                onKeyPressed: {
                                    page.handleSettingsMenuNavigationKey(event.key);
                                }

                                onKeyReleased: {
                                    page.handleSettingsMenuKey(event.key);
                                }
                            }
                        ]
                    }

                    Container {
                        id: settingsAboutRow
                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredWidth: Infinity
                        visible: false
                        preferredHeight: 0
                        leftPadding: 22
                        rightPadding: 18
                        background: (page.settingsSelectedIndex === 5 || focused) ? Color.create("#0086b3") : Color.create("#050505")
                        focusPolicy: FocusPolicy.KeyAndTouch
                        navigation.up: settingsDeveloperRow
                        navigation.upAllowed: true
                        navigation.downAllowed: false
                        navigation.focusPolicy: NavigationFocusPolicy.Focusable

                        layout: DockLayout {
                        }

                        Label {
                            text: qsTr("\uBE0C\uB77C\uC6B0\uC800 \uC815\uBCF4") + Retranslate.onLocaleOrLanguageChanged
                            verticalAlignment: VerticalAlignment.Center
                            textStyle.base: SystemDefaults.TextStyles.PrimaryText
                            textStyle.color: Color.White
                        }

                        onTouchEnter: {
                            page.focusSettingsMenuItem(5);
                        }

                        onFocusedChanged: {
                            if (focused) {
                                page.settingsSelectedIndex = 5;
                            }
                        }

                        keyListeners: [
                            KeyListener {
                                onKeyPressed: {
                                    page.handleSettingsMenuNavigationKey(event.key);
                                }

                                onKeyReleased: {
                                    page.handleSettingsMenuKey(event.key);
                                }
                            }
                        ]
                    }

                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        layoutProperties: StackLayoutProperties {
                            spaceQuota: 1
                        }
                    }
                }
            }
        },
        Dialog {
            id: serverSettingsDialog

            Container {
                preferredWidth: 720
                preferredHeight: 720
                background: Color.create("#66000000")

                layout: DockLayout {
                }

                shortcuts: [
                    DeviceShortcut {
                        type: DeviceShortcuts.BackTap
                        enabled: serverSettingsDialog.opened

                        onTriggered: {
                            page.closeServerSettings();
                        }
                    }
                ]

                Container {
                    horizontalAlignment: HorizontalAlignment.Center
                    verticalAlignment: VerticalAlignment.Center
                    preferredWidth: 560
                    preferredHeight: 238
                    leftPadding: 24
                    rightPadding: 24
                    topPadding: 22
                    bottomPadding: 18
                    background: Color.create("#f2f2f2")

                    layout: StackLayout {
                        orientation: LayoutOrientation.TopToBottom
                    }

                    Label {
                        text: qsTr("\uC11C\uBC84\uC124\uC815") + Retranslate.onLocaleOrLanguageChanged
                        textStyle.base: SystemDefaults.TextStyles.TitleText
                        textStyle.color: Color.Black
                    }

                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredHeight: 1
                        background: Color.create("#c8c8c8")
                    }

                    TextField {
                        id: serverAddressPopupField
                        horizontalAlignment: HorizontalAlignment.Fill
                        text: page.defaultUrl
                        hintText: ""
                        inputMode: TextFieldInputMode.Url
                        clearButtonVisible: true

                        input {
                            submitKey: SubmitKey.Done
                            onSubmitted: {
                                page.saveServerSettings();
                            }
                        }

                        keyListeners: [
                            KeyListener {
                                onKeyPressed: {
                                    if (page.isBackKey(event.key) || page.isEnterKey(event.key)) {
                                        page.acceptInputEvent(event);
                                    }
                                }

                                onKeyReleased: {
                                    if (page.isBackKey(event.key)) {
                                        page.acceptInputEvent(event);
                                        page.closeServerSettings();
                                    } else if (event.key === 10 || event.key === 13) {
                                        page.acceptInputEvent(event);
                                        page.saveServerSettings();
                                    }
                                }
                            }
                        ]
                    }

                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredHeight: 14
                    }

                    Container {
                        horizontalAlignment: HorizontalAlignment.Right
                        layout: StackLayout {
                            orientation: LayoutOrientation.LeftToRight
                        }

                        Button {
                            text: qsTr("\uCDE8\uC18C") + Retranslate.onLocaleOrLanguageChanged
                            preferredWidth: 120

                            onClicked: {
                                page.closeServerSettings();
                            }
                        }

                        Button {
                            text: qsTr("\uC800\uC7A5") + Retranslate.onLocaleOrLanguageChanged
                            preferredWidth: 120

                            onClicked: {
                                page.saveServerSettings();
                            }
                        }
                    }
                }
            }
        },
        Sheet {
            id: legacyServerSettingsSheet

            Page {
                titleBar: TitleBar {
                    title: qsTr("서버설정") + Retranslate.onLocaleOrLanguageChanged

                    dismissAction: ActionItem {
                        title: qsTr("취소") + Retranslate.onLocaleOrLanguageChanged

                        onTriggered: {
                            serverSettingsDialog.close();
                        }
                    }

                    acceptAction: ActionItem {
                        title: qsTr("저장") + Retranslate.onLocaleOrLanguageChanged

                        onTriggered: {
                            page.saveServerSettings();
                        }
                    }
                }

                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                    leftPadding: 18
                    rightPadding: 18
                    topPadding: 18
                    bottomPadding: 18

                    layout: StackLayout {
                        orientation: LayoutOrientation.TopToBottom
                    }

                    Label {
                        text: qsTr("현재 설정된 서버") + Retranslate.onLocaleOrLanguageChanged
                        textStyle.base: SystemDefaults.TextStyles.SmallText
                    }

                    Label {
                        text: page.defaultUrl
                        multiline: true
                        textStyle.base: SystemDefaults.TextStyles.BodyText
                    }

                    TextField {
                        id: serverAddressField
                        text: page.defaultUrl
                        hintText: qsTr("서버 주소") + Retranslate.onLocaleOrLanguageChanged
                        inputMode: TextFieldInputMode.Url
                        clearButtonVisible: true

                        input {
                            submitKey: SubmitKey.Done
                            onSubmitted: {
                                page.saveServerSettings();
                            }
                        }

                        keyListeners: [
                            KeyListener {
                                onKeyReleased: {
                                    if (event.key === 10 || event.key === 13) {
                                        page.saveServerSettings();
                                    }
                                }
                            }
                        ]
                    }
                }
            }
        }
    ]

    property string defaultUrl: appSettings.serverAddress()
    property string defaultScheme: "http"
    property string currentUrl: defaultUrl
    property string displayUrl: "about:blank"
    property int loadingProgress: 1
    property bool loading: false
    property bool navigationActive: true
    property string chromeMode: "collapsed"
    property bool addressEditingLocked: false
    property real addressPanelOpenedAt: 0
    property bool mainMenuClosing: false
    property int menuSelectedIndex: 0
    property string menuView: "main"
    property bool settingsMenuClosing: false
    property int settingsSelectedIndex: 0
    property int settingsMenuItemCount: 1
    property real serverSettingsClosedAt: 0
    property bool addressEditDraftActive: false
    property string addressEditDraft: ""
    property string koreanInputDraft: ""
    property bool inputAltDown: false
    property real suppressInputSubmitUntil: 0
    property real lastInputSubmitAt: 0
    property bool chromeViewLoaded: false
    property bool koreanInputLoaded: false
    property int addressBarHeight: 30
    property int addressPanelHeight: 76
    property int bottomEdgeScrollBandHeight: 48
    property int topChromeHeight: (chromeMode === "collapsed" || chromeMode === "active") ? addressBarHeight : addressPanelHeight

    onChromeModeChanged: {
        syncChromeView(false, false);
    }

    onDisplayUrlChanged: {
        syncChromeView(false, false);
    }

    onAddressEditDraftChanged: {
        if (chromeMode === "editing") {
            syncChromeView(false, false);
        }
    }

    function trimText(input) {
        var trimmed = input.replace(/^\s+|\s+$/g, "");

        return trimmed;
    }

    function stripTrailingSlash(input) {
        return input.replace(/\/+$/g, "");
    }

    function normalizeServerAddress(input) {
        var trimmed = trimText(input);

        if (trimmed.length === 0) {
            trimmed = appSettings.defaultServerAddress();
        }

        if (trimmed.indexOf("://") < 0) {
            trimmed = defaultScheme + "://" + trimmed;
        }

        return stripTrailingSlash(trimmed);
    }

    function normalizeDisplayAddress(input) {
        var trimmed = trimText(input);

        if (trimmed.length === 0) {
            return "";
        }

        return trimmed.replace(/^[a-zA-Z][a-zA-Z0-9+.-]*:\/\//, "");
    }

    function buildBrowserviceGotoUrl(input) {
        var target = normalizeDisplayAddress(input);

        if (target.length === 0) {
            return normalizeServerAddress(defaultUrl);
        }

        return normalizeServerAddress(defaultUrl) + "/goto/" + target;
    }

    function quoteForJavaScript(input) {
        return "'" + String(input).replace(/\\/g, "\\\\").replace(/'/g, "\\'").replace(/\r/g, "\\r").replace(/\n/g, "\\n") + "'";
    }

    function chromeAddressValue() {
        if (chromeMode === "editing" || chromeMode === "expanded") {
            return addressEditDraft;
        }

        return displayUrl.length > 0 ? displayUrl : "about:blank";
    }

    function syncChromeView(focusInput, selectText) {
        if (!chromeViewLoaded || chromeMode === "korean") {
            return;
        }

        try {
            if (focusInput || chromeMode === "expanded") {
                chromeView.requestFocus();
            }

            chromeView.evaluateJavaScript(
                "if (window.BBChrome) BBChrome.setState(" +
                quoteForJavaScript(chromeMode) + "," +
                quoteForJavaScript(chromeAddressValue()) + "," +
                (focusInput ? "true" : "false") + "," +
                (selectText ? "true" : "false") +
                ");"
            );
        } catch (e) {
        }
    }

    function updateAddressInput(focusInput, selectText) {
        if (!chromeViewLoaded || (chromeMode !== "editing" && chromeMode !== "expanded")) {
            return;
        }

        syncChromeView(focusInput, selectText);
    }

    function updateKoreanInput(focusInput) {
        if (!koreanInputLoaded || chromeMode !== "korean") {
            return;
        }

        try {
            if (focusInput) {
                koreanInputView.requestFocus();
            }

            koreanInputView.evaluateJavaScript(
                "if (window.BBInputPanel) BBInputPanel.setValue(" +
                quoteForJavaScript(koreanInputDraft) + "," +
                (focusInput ? "true" : "false") +
                ", false);"
            );
        } catch (e) {
        }
    }

    function submitKoreanInputView() {
        try {
            koreanInputView.evaluateJavaScript("if (window.BBInputPanel) BBInputPanel.submit();");
        } catch (e) {
        }
    }

    function handleInputPanelNavigation(request) {
        var url = request.url && request.url.toString ? request.url.toString() : ("" + request.url);
        var addressPrefix = "bbinput-address://submit/";
        var koreanPrefix = "bbinput-korean://submit/";

        if (url.indexOf(addressPrefix) === 0) {
            request.ignore();
            addressEditDraft = decodeURIComponent(url.substr(addressPrefix.length));
            goToAddressText(addressEditDraft);
        } else if (url.indexOf(koreanPrefix) === 0) {
            request.ignore();
            koreanInputDraft = decodeURIComponent(url.substr(koreanPrefix.length));
            sendKoreanInputText(koreanInputDraft);
        }
    }

    function handleInputPanelMessage(data) {
        var text = "" + data;
        var addressPrefix = "bbinput-address:";
        var koreanPrefix = "bbinput-korean:";

        if (text.indexOf(addressPrefix) === 0) {
            addressEditDraft = decodeURIComponent(text.substr(addressPrefix.length));
            goToAddressText(addressEditDraft);
        } else if (text.indexOf(koreanPrefix) === 0) {
            koreanInputDraft = decodeURIComponent(text.substr(koreanPrefix.length));
            sendKoreanInputText(koreanInputDraft);
        }
    }

    function handleChromeMessage(data) {
        var text = "" + data;
        var submitPrefix = "bbchrome-submit:";

        if (text === "bbchrome-active") {
            showActiveTab();
        } else if (text === "bbchrome-collapse") {
            hideActiveTab();
        } else if (text === "bbchrome-expand") {
            expandChrome();
        } else if (text === "bbchrome-editing") {
            lockAddressEditingFromChrome();
        } else if (text === "bbchrome-panel-left") {
            if (chromeMode === "expanded") {
                collapseTopChrome();
            }
        } else if (text === "bbchrome-scroll-up") {
            startBrowserviceTopEdgeScroll();
        } else if (text.indexOf(submitPrefix) === 0) {
            addressEditDraft = decodeURIComponent(text.substr(submitPrefix.length));
            goToAddressText(addressEditDraft);
        }
    }

    function goToAddressText(input) {
        if (shouldSuppressInputSubmit()) {
            return;
        }

        var target = normalizeDisplayAddress(input);

        loadingProgress = 1;
        navigationActive = true;
        displayUrl = target.length > 0 ? target : "about:blank";
        currentUrl = buildBrowserviceGotoUrl(target);
        addressEditDraftActive = false;
        addressEditDraft = "";
        addressEditingLocked = false;
        resetBrowserChromeState();
        chromeMode = "collapsed";
        syncChromeView(false, false);
    }

    function goToAddress() {
        goToAddressText(addressEditDraft);
    }

    function showActiveTab() {
        if (chromeMode === "collapsed") {
            chromeMode = "active";
            syncChromeView(false, false);
        }
    }

    function hideActiveTab() {
        if (chromeMode === "active") {
            stopBrowserviceEdgeScroll();
            chromeMode = "collapsed";
            syncChromeView(false, false);
            browserView.requestFocus();
        }
    }

    function collapseTopChrome() {
        if (chromeMode === "editing" && addressEditingLocked) {
            addressEditDraftActive = true;
            return;
        }

        if (chromeMode === "expanded") {
            setBrowserChromePanelOpen(false);
            addressEditingLocked = false;
            addressEditDraftActive = false;
            addressEditDraft = "";
            chromeMode = "collapsed";
            syncChromeView(false, false);
        } else if (chromeMode === "active" || chromeMode === "editing") {
            resetBrowserChromeState();
            addressEditingLocked = false;
            chromeMode = "collapsed";
            syncChromeView(false, false);
        }
    }

    function nowMs() {
        return new Date().getTime();
    }

    function isEnterKey(key) {
        return key === 10 || key === 13;
    }

    function isAltKey(key) {
        return key === 18 || key === 16777251 || key === 16781571;
    }

    function inputEventKey(input) {
        return (typeof input === "number") ? input : input.key;
    }

    function inputEventHasAlt(input) {
        if (typeof input === "number" || !input || typeof input.modifiers === "undefined") {
            return false;
        }

        return (input.modifiers & 134217728) !== 0;
    }

    function acceptInputEvent(input) {
        if (typeof input !== "number" && input && typeof input.accepted !== "undefined") {
            input.accepted = true;
        }
    }

    function isPlainSubmitEnter(input) {
        var key = inputEventKey(input);
        if (!isEnterKey(key) || inputAltDown || inputEventHasAlt(input) || shouldSuppressInputSubmit()) {
            return false;
        }

        if (typeof input !== "number" && input && typeof input.text === "string" && input.text.length === 0) {
            return false;
        }

        return true;
    }

    function markInputLanguageSwitch() {
        suppressInputSubmitUntil = nowMs() + 900;
    }

    function shouldSuppressInputSubmit() {
        return nowMs() < suppressInputSubmitUntil;
    }

    function beginInputSubmit() {
        if (shouldSuppressInputSubmit()) {
            return false;
        }

        var now = nowMs();
        if (now - lastInputSubmitAt < 250) {
            return false;
        }

        lastInputSubmitAt = now;
        return true;
    }

    function submitAddressInput() {
        if (beginInputSubmit()) {
            goToAddress();
        }
    }

    function submitKoreanInput() {
        if (beginInputSubmit()) {
            sendKoreanInput();
        }
    }

    function handleInputKeyPressed(input) {
        var key = inputEventKey(input);

        if (isAltKey(key)) {
            inputAltDown = true;
            return false;
        }

        if (isEnterKey(key) && (inputAltDown || inputEventHasAlt(input))) {
            inputAltDown = true;
            markInputLanguageSwitch();
            return false;
        }

        return false;
    }

    function handleInputKeyReleased(input) {
        var key = inputEventKey(input);

        if (isEnterKey(key) && (inputAltDown || inputEventHasAlt(input) || shouldSuppressInputSubmit())) {
            markInputLanguageSwitch();
            return false;
        }

        if (isAltKey(key)) {
            inputAltDown = false;
            markInputLanguageSwitch();
            return false;
        }

        return false;
    }

    function isBackKey(key) {
        return key === 16777313 || key === 16777216 || key === 16908289;
    }

    function focusMainMenuItem(index) {
        menuSelectedIndex = 0;
        menuServerSettingsRow.requestFocus();
    }

    function activateMainMenuItem() {
        openSettingsMenu();
    }

    function handleMainMenuNavigationKey(key) {
        if (!mainMenuDialog.opened) {
            return;
        }

        focusMainMenuItem(0);
    }

    function handleMainMenuKey(key) {
        if (!mainMenuDialog.opened) {
            return;
        }

        if (isBackKey(key)) {
            closeMainMenu();
        } else if (key === 10 || key === 13 || key === 32) {
            activateMainMenuItem();
        }
    }

    function focusSettingsMenuItem(index) {
        settingsSelectedIndex = Math.max(0, Math.min(settingsMenuItemCount - 1, index));
        settingsServerRow.requestFocus();
    }

    function activateSettingsMenuItem() {
        if (settingsSelectedIndex === 0) {
            openServerSettings();
        }
    }

    function handleSettingsMenuNavigationKey(key) {
        if (!settingsMenuDialog.opened) {
            return;
        }

        if (key === 16777235) {
            focusSettingsMenuItem(settingsSelectedIndex - 1);
        } else if (key === 16777237) {
            focusSettingsMenuItem(settingsSelectedIndex + 1);
        }
    }

    function handleSettingsMenuKey(key) {
        if (!settingsMenuDialog.opened) {
            return;
        }

        if (isBackKey(key)) {
            closeSettingsMenu();
        } else if (key === 10 || key === 13 || key === 32) {
            activateSettingsMenuItem();
        }
    }

    function leaveAddressEditing(discardText) {
        if (chromeMode === "editing") {
            if (discardText) {
                addressEditDraftActive = false;
                addressEditDraft = "";
            } else {
                addressEditDraftActive = true;
            }

            addressEditingLocked = false;
            addressPanelOpenedAt = nowMs();
            chromeMode = "active";
            setBrowserChromePanelOpen(false);
            syncChromeView(false, false);
            chromeView.requestFocus();
        }
    }

    function handleAddressBackRequest() {
        if (chromeMode !== "editing") {
            return;
        }

        addressEditDraftActive = false;
        leaveAddressEditing(true);
    }

    function goBackInBrowservice() {
        loadingProgress = 1;
        navigationActive = true;
        browserView.goBack();
    }

    function openMainMenu() {
        if (mainMenuClosing) {
            return;
        }
        mainMenuDialog.open();
    }

    function closeMainMenu() {
        if (!mainMenuDialog.opened || mainMenuClosing) {
            return;
        }

        mainMenuClosing = true;
        menuPanelClose.play();
    }

    function openSettingsMenu() {
        if (!mainMenuDialog.opened) {
            return;
        }

        mainMenuClosing = false;
        mainMenuDialog.close();
        settingsSelectedIndex = 0;
        settingsMenuDialog.open();
    }

    function closeSettingsMenu() {
        if (!settingsMenuDialog.opened || settingsMenuClosing) {
            return;
        }

        settingsMenuClosing = true;
        settingsPanelClose.play();
    }

    function openServerSettings() {
        if (nowMs() - serverSettingsClosedAt < 350) {
            return;
        }

        serverAddressPopupField.text = defaultUrl;
        serverSettingsDialog.open();
        serverAddressPopupField.requestFocus();
    }

    function closeServerSettings() {
        if (!serverSettingsDialog.opened) {
            return;
        }

        serverSettingsClosedAt = nowMs();
        serverSettingsDialog.close();
        settingsServerRow.requestFocus();
    }

    function saveServerSettings() {
        if (!serverSettingsDialog.opened) {
            return;
        }

        var normalized = normalizeServerAddress(serverAddressPopupField.text);
        defaultUrl = normalized;
        appSettings.setServerAddress(normalized);
        serverAddressPopupField.text = normalized;
        closeServerSettings();
    }

    function openKoreanInputPanel() {
        if (chromeMode === "editing" || chromeMode === "korean") {
            return;
        }

        captureBrowserviceTextFocusPoint();
        resetBrowserChromeState();
        chromeMode = "korean";
        setBrowserChromePanelOpen(true);
        updateKoreanInput(true);
    }

    function closeKoreanInputPanel(discardText) {
        if (chromeMode !== "korean") {
            return;
        }

        if (discardText) {
            koreanInputDraft = "";
        }

        resetBrowserChromeState();
        chromeMode = "collapsed";
        syncChromeView(false, false);
    }

    function handleKoreanBackRequest() {
        if (chromeMode !== "korean") {
            return;
        }

        closeKoreanInputPanel(false);
    }

    function textToCodePoints(text) {
        var codePoints = [];

        for (var i = 0; i < text.length; ++i) {
            var code = text.charCodeAt(i);

            if (code >= 0xD800 && code <= 0xDBFF && i + 1 < text.length) {
                var low = text.charCodeAt(i + 1);
                if (low >= 0xDC00 && low <= 0xDFFF) {
                    codePoints.push(0x10000 + ((code - 0xD800) << 10) + (low - 0xDC00));
                    ++i;
                    continue;
                }
            }

            codePoints.push(code);
        }

        return codePoints;
    }

    function captureBrowserviceTextFocusPoint() {
        evaluateInBrowser(
            "(function() {" +
            "if (typeof mouseX !== 'undefined' && typeof mouseY !== 'undefined') {" +
            "    window.__bb10KoreanFocusX = mouseX | 0;" +
            "    window.__bb10KoreanFocusY = mouseY | 0;" +
            "}" +
            "})();"
        );
    }

    function sendTextToBrowservice(text) {
        var codePoints = textToCodePoints(text);
        if (codePoints.length === 0) {
            return;
        }

        evaluateInBrowser(
            "(function() {" +
            "if (typeof putEvent !== 'function' || typeof encodeKey !== 'function') return;" +
            "if (typeof window.focus === 'function') window.focus();" +
            "var x = (typeof window.__bb10KoreanFocusX === 'number') ? window.__bb10KoreanFocusX : ((typeof mouseX !== 'undefined') ? (mouseX | 0) : null);" +
            "var y = (typeof window.__bb10KoreanFocusY === 'number') ? window.__bb10KoreanFocusY : ((typeof mouseY !== 'undefined') ? (mouseY | 0) : null);" +
            "if (x !== null && y !== null) {" +
            "    putEvent('MDN_' + x + '_' + y + '_0');" +
            "    putEvent('MUP_' + x + '_' + y + '_0');" +
            "}" +
            "var codePoints = [" + codePoints.join(",") + "];" +
            "window.__bb10KoreanFocusX = null;" +
            "window.__bb10KoreanFocusY = null;" +
            "setTimeout(function() {" +
            "    for (var i = 0; i < codePoints.length; ++i) {" +
            "        putEvent('KPR_' + encodeKey(codePoints[i]));" +
            "    }" +
            "}, (x !== null && y !== null) ? 90 : 0);" +
            "})();"
        );
    }

    function sendKoreanInputText(text) {
        if (chromeMode !== "korean") {
            return;
        }

        if (shouldSuppressInputSubmit()) {
            koreanInputDraft = text;
            updateKoreanInput(true);
            return;
        }

        koreanInputDraft = "";
        closeKoreanInputPanel(true);
        browserView.requestFocus();
        sendTextToBrowservice(text);
    }

    function sendKoreanInput() {
        submitKoreanInputView();
    }

    function expandChrome() {
        if (chromeMode === "expanded" || chromeMode === "editing" || chromeMode === "korean") {
            return;
        }

        openAddressPanel();
    }

    function openAddressPanel() {
        resetBrowserChromeState();
        addressEditingLocked = false;
        if (!addressEditDraftActive) {
            addressEditDraft = displayUrl.length > 0 ? displayUrl : "about:blank";
            addressEditDraftActive = true;
        }
        addressPanelOpenedAt = nowMs();
        chromeMode = "expanded";
        setBrowserChromePanelOpen(true);
        chromeView.requestFocus();
        updateAddressInput(false, false);
    }

    function editAddress() {
        resetBrowserChromeState();
        addressEditingLocked = true;
        if (!addressEditDraftActive) {
            addressEditDraft = displayUrl.length > 0 ? displayUrl : "about:blank";
            addressEditDraftActive = true;
        }
        addressPanelOpenedAt = nowMs();
        chromeMode = "editing";
        setBrowserChromePanelOpen(true);
        updateAddressInput(true, true);
    }

    function lockAddressEditingFromChrome() {
        if (chromeMode !== "expanded") {
            return;
        }

        addressEditingLocked = true;
        chromeMode = "editing";
        updateAddressInput(true, true);
    }

    function evaluateInBrowser(script) {
        try {
            browserView.evaluateJavaScript(script);
        } catch (e) {
        }
    }

    function sendBrowserviceWheel(delta) {
        evaluateInBrowser(
            "(function() {" +
            "if (typeof putEvent !== 'function') return;" +
            "var w = window.innerWidth || (document.documentElement && document.documentElement.clientWidth) || 0;" +
            "var h = window.innerHeight || (document.documentElement && document.documentElement.clientHeight) || 0;" +
            "var x = (w > 0) ? ((w / 2) | 0) : ((typeof mouseX !== 'undefined') ? (mouseX | 0) : 10);" +
            "var y = (h > 0) ? ((h / 2) | 0) : ((typeof mouseY !== 'undefined') ? (mouseY | 0) : 10);" +
            "putEvent('MWH_' + x + '_' + y + '_' + (" + (delta | 0) + "));" +
            "})();"
        );
    }

    function startBrowserviceTopEdgeScroll() {
        evaluateInBrowser(
            "(function() {" +
            "if (window.__bb10StartTopEdgeScroll) window.__bb10StartTopEdgeScroll();" +
            "})();"
        );
    }

    function startBrowserviceBottomEdgeScroll() {
        evaluateInBrowser(
            "(function() {" +
            "if (window.__bb10StartBottomEdgeScroll) window.__bb10StartBottomEdgeScroll();" +
            "})();"
        );
    }

    function stopBrowserviceEdgeScroll() {
        evaluateInBrowser(
            "(function() {" +
            "if (window.__bb10StopEdgeScroll) window.__bb10StopEdgeScroll();" +
            "})();"
        );
    }

    function resetBrowserChromeState() {
        evaluateInBrowser(
            "(function() {" +
            "var root = document.documentElement;" +
            "if (root) {" +
            "    var name = root.className || '';" +
            "    root.className = name.replace(/(^|\\s)bb10-chrome-hot(?=\\s|$)/g, ' ').replace(/^\\s+|\\s+$/g, '').replace(/\\s+/g, ' ');" +
            "}" +
            "if (window.__bb10ChromeResetHotZone) window.__bb10ChromeResetHotZone();" +
            "})();"
        );
    }

    function setBrowserChromePanelOpen(open) {
        evaluateInBrowser(
            "(function() {" +
            "if (window.__bb10ChromeSetPanelOpen) window.__bb10ChromeSetPanelOpen(" + (open ? "true" : "false") + ");" +
            "})();"
        );
    }

    function installTouchWheelSupport() {
        evaluateInBrowser(
            "(function() {" +
            "if (window.__bb10TouchWheelInstalled === 18) return;" +
            "window.__bb10TouchWheelInstalled = 18;" +
            "var lastX = 0;" +
            "var lastY = 0;" +
            "var touchStartX = 0;" +
            "var touchStartY = 0;" +
            "var active = false;" +
            "var pendingDelta = 0;" +
            "var pumpTimer = null;" +
            "var deltaScale = 3.2;" +
            "var sendThreshold = 1;" +
            "var maxDeltaPerEvent = 120;" +
            "var pumpInterval = 8;" +
            "var touchMode = '';" +
            "var dragStarted = false;" +
            "var dragThreshold = 10;" +
            "var edgeScrollTimer = null;" +
            "var edgeScrollDirection = 0;" +
            "var edgeScrollX = 0;" +
            "var bottomEdgeScrollBand = " + page.bottomEdgeScrollBandHeight + ";" +
            "var edgeScrollDelta = 30;" +
            "var edgeScrollInterval = 24;" +
            "var edgeScrollHoldMs = 220;" +
            "var edgeScrollLastMoveAt = 0;" +
            "var topEdgeRepeatCount = 0;" +
            "var lastTopEdgeRepeatAt = 0;" +
            "var edgeRepeatWindowMs = 180;" +
            "var edgePointerSeen = false;" +
            "var lastEdgePointerY = 0;" +
            "var bottomEdgeRepeatCount = 0;" +
            "var lastBottomEdgeRepeatAt = 0;" +
            "var lastHandledMouseMoveAt = -1;" +
            "var chromeEdgeHeight = 1;" +
            "var chromeCloseHeight = 3;" +
            "var chromeHotZoneActive = false;" +
            "var chromeCursorHidden = false;" +
            "var chromeCollapseTimer = null;" +
            "var chromeCursorStyleId = 'bb10ChromeCursorStyle';" +
            "var pointerSeen = false;" +
            "var edgeArmed = false;" +
            "var lastPointerY = 0;" +
            "var hiddenPointerKnown = false;" +
            "var hiddenPointerX = 0;" +
            "var hiddenPointerY = 0;" +
            "var chromePanelOpen = false;" +
            "var panelPointerSeen = false;" +
            "var panelAnchorY = 0;" +
            "var chromePanelCloseDelta = 6;" +
            "function notifyChrome(message) {" +
            "    if (window.navigator && navigator.cascades && navigator.cascades.postMessage) {" +
            "        navigator.cascades.postMessage(message);" +
            "    }" +
            "}" +
            "function cancelChromeCollapse() {" +
            "    if (chromeCollapseTimer !== null) {" +
            "        clearTimeout(chromeCollapseTimer);" +
            "        chromeCollapseTimer = null;" +
            "    }" +
            "}" +
            "function ensureChromeCursorStyle() {" +
            "    if (document.getElementById(chromeCursorStyleId)) return;" +
            "    var style = document.createElement('style');" +
            "    style.id = chromeCursorStyleId;" +
            "    style.type = 'text/css';" +
            "    style.appendChild(document.createTextNode('html.bb10-chrome-hot, html.bb10-chrome-hot * { cursor: none !important; }'));" +
            "    (document.getElementsByTagName('head')[0] || document.documentElement).appendChild(style);" +
            "}" +
            "function setChromeCursorHidden(hidden) {" +
            "    ensureChromeCursorStyle();" +
            "    chromeCursorHidden = !!hidden;" +
            "    var root = document.documentElement;" +
            "    var name = root.className || '';" +
            "    name = name.replace(/(^|\\s)bb10-chrome-hot(?=\\s|$)/g, ' ');" +
            "    if (hidden) name += ' bb10-chrome-hot';" +
            "    root.className = name.replace(/^\\s+|\\s+$/g, '').replace(/\\s+/g, ' ');" +
            "}" +
            "function captureChromePointer(x, y) {" +
            "    hiddenPointerKnown = true;" +
            "    hiddenPointerX = x | 0;" +
            "    hiddenPointerY = Math.max(0, y | 0);" +
            "}" +
            "function restoreChromePointer() {" +
            "    if (!hiddenPointerKnown) return;" +
            "    if (typeof mouseX !== 'undefined') mouseX = hiddenPointerX;" +
            "    if (typeof mouseY !== 'undefined') mouseY = hiddenPointerY;" +
            "    if (typeof putEvent === 'function') {" +
            "        putEvent('MMO_' + hiddenPointerX + '_' + hiddenPointerY);" +
            "    } else if (typeof mouseMoved !== 'undefined') {" +
            "        mouseMoved = true;" +
            "        if (typeof newEventNotify === 'function') newEventNotify();" +
            "    }" +
            "}" +
            "function showChromeHotZone(x, y) {" +
            "    cancelChromeCollapse();" +
            "    if (!chromeHotZoneActive) {" +
            "        chromeHotZoneActive = true;" +
            "        captureChromePointer(x, y);" +
            "        setChromeCursorHidden(true);" +
            "        notifyChrome('chrome-active');" +
            "    }" +
            "    edgeScrollX = x | 0;" +
            "    topEdgeRepeatCount = 0;" +
            "    lastTopEdgeRepeatAt = 0;" +
            "}" +
            "function collapseChromeHotZoneSoon() {" +
            "    if (!chromeHotZoneActive) return;" +
            "    stopEdgeScroll();" +
            "    cancelChromeCollapse();" +
            "    restoreChromePointer();" +
            "    chromeHotZoneActive = false;" +
            "    topEdgeRepeatCount = 0;" +
            "    lastTopEdgeRepeatAt = 0;" +
            "    setChromeCursorHidden(false);" +
            "    notifyChrome('chrome-collapsed');" +
            "}" +
            "function isChromeEdge(event) {" +
            "    if (!event) event = window.event;" +
            "    return event && ((event.clientY | 0) <= chromeEdgeHeight);" +
            "}" +
            "function activateChromeFromPointer(event) {" +
            "    if (!isChromeEdge(event)) return true;" +
            "    stopEdgeScroll();" +
            "    cancelChromeCollapse();" +
            "    edgeArmed = false;" +
            "    captureChromePointer(event.clientX | 0, event.clientY | 0);" +
            "    setChromeCursorHidden(true);" +
            "    notifyChrome('chrome-expand');" +
            "    swallowEvent(event);" +
            "    return false;" +
            "}" +
            "function updateChromeHotZone(x, y) {" +
            "    x = x | 0;" +
            "    y = y | 0;" +
            "    if (!pointerSeen) {" +
            "        pointerSeen = true;" +
            "        lastPointerY = y;" +
            "        edgeArmed = y >= chromeCloseHeight;" +
            "        return;" +
            "    }" +
            "    var movingUp = y < lastPointerY;" +
            "    var atChromeEdge = y <= chromeEdgeHeight;" +
            "    var leftChromeEdge = y >= chromeCloseHeight;" +
            "    var sameTopEdge = y === lastPointerY && atChromeEdge;" +
            "    if (chromeHotZoneActive) {" +
            "        if (leftChromeEdge) {" +
            "            collapseChromeHotZoneSoon();" +
            "        } else if (atChromeEdge) {" +
            "            if (movingUp) {" +
            "                topEdgeRepeatCount = 0;" +
            "                startTopEdgeScroll();" +
            "            } else if (sameTopEdge) {" +
            "                var now = new Date().getTime();" +
            "                if (now - lastTopEdgeRepeatAt > edgeRepeatWindowMs) topEdgeRepeatCount = 0;" +
            "                lastTopEdgeRepeatAt = now;" +
            "                topEdgeRepeatCount += 1;" +
            "                if (topEdgeRepeatCount >= 2) startTopEdgeScroll();" +
            "            }" +
            "        } else {" +
            "            topEdgeRepeatCount = 0;" +
            "        }" +
            "        lastPointerY = y;" +
            "        return;" +
            "    }" +
            "    if (leftChromeEdge) {" +
            "        edgeArmed = true;" +
            "        collapseChromeHotZoneSoon();" +
            "    } else if (atChromeEdge && edgeArmed) {" +
            "        edgeArmed = false;" +
            "        showChromeHotZone(x, y);" +
            "    }" +
            "    lastPointerY = y;" +
            "}" +
            "function resetChromeHotZone() {" +
            "    var shouldRestorePointer = chromeHotZoneActive || chromePanelOpen || chromeCursorHidden;" +
            "    stopEdgeScroll();" +
            "    cancelChromeCollapse();" +
            "    if (shouldRestorePointer) restoreChromePointer();" +
            "    chromeHotZoneActive = false;" +
            "    chromePanelOpen = false;" +
            "    panelPointerSeen = false;" +
            "    panelAnchorY = 0;" +
            "    pointerSeen = false;" +
            "    edgeArmed = false;" +
            "    setChromeCursorHidden(false);" +
            "}" +
            "function setChromePanelOpen(open) {" +
            "    chromePanelOpen = !!open;" +
            "    panelPointerSeen = false;" +
            "    panelAnchorY = 0;" +
            "    if (chromePanelOpen) {" +
            "        stopEdgeScroll();" +
            "        cancelChromeCollapse();" +
            "        chromeHotZoneActive = false;" +
            "        pointerSeen = false;" +
            "        edgeArmed = false;" +
            "        setChromeCursorHidden(false);" +
            "        restoreChromePointer();" +
            "    } else {" +
            "        restoreChromePointer();" +
            "    }" +
            "}" +
            "function startTopEdgeScroll() {" +
            "    if (active || chromePanelOpen) return;" +
            "    edgeScrollX = (viewportWidth() / 2) | 0;" +
            "    edgeScrollDirection = 1;" +
            "    edgeScrollLastMoveAt = new Date().getTime();" +
            "    if (edgeScrollTimer === null) pumpEdgeScroll();" +
            "}" +
            "function startBottomEdgeScroll() {" +
            "    if (active || chromePanelOpen) return;" +
            "    edgeScrollX = (viewportWidth() / 2) | 0;" +
            "    edgeScrollDirection = -1;" +
            "    edgeScrollLastMoveAt = new Date().getTime();" +
            "    if (edgeScrollTimer === null) pumpEdgeScroll();" +
            "}" +
            "function updateChromePanelPointer(y) {" +
            "    y = y | 0;" +
            "    if (!panelPointerSeen) {" +
            "        panelPointerSeen = true;" +
            "        panelAnchorY = y;" +
            "        return;" +
            "    }" +
            "    if (y < panelAnchorY) {" +
            "        panelAnchorY = y;" +
            "        return;" +
            "    }" +
            "    if (y >= panelAnchorY + chromePanelCloseDelta) {" +
            "        panelPointerSeen = false;" +
            "        notifyChrome('chrome-panel-left');" +
            "    }" +
            "}" +
            "window.__bb10ChromeResetHotZone = resetChromeHotZone;" +
            "window.__bb10ChromeSetPanelOpen = setChromePanelOpen;" +
            "window.__bb10StartTopEdgeScroll = startTopEdgeScroll;" +
            "window.__bb10StartBottomEdgeScroll = startBottomEdgeScroll;" +
            "window.__bb10StopEdgeScroll = stopEdgeScroll;" +
            "function clamp(value, minValue, maxValue) {" +
            "    return Math.max(minValue, Math.min(maxValue, value));" +
            "}" +
            "function stopEvent(event) {" +
            "    if (event.preventDefault) event.preventDefault();" +
            "    event.returnValue = false;" +
            "}" +
            "function swallowEvent(event) {" +
            "    stopEvent(event);" +
            "    if (event.stopImmediatePropagation) event.stopImmediatePropagation();" +
            "    else if (event.stopPropagation) event.stopPropagation();" +
            "    event.cancelBubble = true;" +
            "}" +
            "function sendWheel(x, y, delta) {" +
            "    if (typeof putEvent !== 'function') return;" +
            "    x = x | 0;" +
            "    y = y | 0;" +
            "    delta = clamp(delta | 0, -maxDeltaPerEvent, maxDeltaPerEvent);" +
            "    if (delta === 0) return;" +
            "    if (typeof mouseX !== 'undefined') mouseX = x;" +
            "    if (typeof mouseY !== 'undefined') mouseY = y;" +
            "    putEvent('MWH_' + x + '_' + y + '_' + delta);" +
            "}" +
            "function sendMouseMove(x, y) {" +
            "    if (typeof putEvent !== 'function') return;" +
            "    x = x | 0;" +
            "    y = y | 0;" +
            "    if (typeof mouseX !== 'undefined') mouseX = x;" +
            "    if (typeof mouseY !== 'undefined') mouseY = y;" +
            "    putEvent('MMO_' + x + '_' + y);" +
            "}" +
            "function startTouchDrag(x, y) {" +
            "    if (dragStarted || typeof putEvent !== 'function') return;" +
            "    dragStarted = true;" +
            "    x = x | 0;" +
            "    y = y | 0;" +
            "    if (typeof mouseX !== 'undefined') mouseX = x;" +
            "    if (typeof mouseY !== 'undefined') mouseY = y;" +
            "    putEvent('MDN_' + x + '_' + y + '_0');" +
            "}" +
            "function finishTouchDrag(x, y) {" +
            "    if (!dragStarted || typeof putEvent !== 'function') return;" +
            "    dragStarted = false;" +
            "    x = x | 0;" +
            "    y = y | 0;" +
            "    if (typeof mouseX !== 'undefined') mouseX = x;" +
            "    if (typeof mouseY !== 'undefined') mouseY = y;" +
            "    putEvent('MUP_' + x + '_' + y + '_0');" +
            "}" +
            "function viewportWidth() {" +
            "    return window.innerWidth || (document.documentElement && document.documentElement.clientWidth) || (document.body && document.body.clientWidth) || 0;" +
            "}" +
            "function viewportHeight() {" +
            "    return window.innerHeight || (document.documentElement && document.documentElement.clientHeight) || (document.body && document.body.clientHeight) || 0;" +
            "}" +
            "function stopEdgeScroll() {" +
            "    edgeScrollDirection = 0;" +
            "    if (edgeScrollTimer !== null) {" +
            "        clearTimeout(edgeScrollTimer);" +
            "        edgeScrollTimer = null;" +
            "    }" +
            "}" +
            "function scheduleEdgeScroll() {" +
            "    if (edgeScrollTimer !== null) return;" +
            "    edgeScrollTimer = setTimeout(pumpEdgeScroll, edgeScrollInterval);" +
            "}" +
            "function pumpEdgeScroll() {" +
            "    edgeScrollTimer = null;" +
            "    if (edgeScrollDirection === 0 || active || chromePanelOpen) return;" +
            "    var age = new Date().getTime() - edgeScrollLastMoveAt;" +
            "    if (age > edgeScrollHoldMs) {" +
            "        stopEdgeScroll();" +
            "        return;" +
            "    }" +
            "    sendEdgeWheel(edgeScrollDirection);" +
            "    scheduleEdgeScroll();" +
            "}" +
            "function sendEdgeWheel(direction) {" +
            "    var h = viewportHeight();" +
            "    var wheelY = h > 0 ? ((h / 2) | 0) : 10;" +
            "    var wheelX = (viewportWidth() / 2) | 0;" +
            "    sendWheel(wheelX, wheelY, direction > 0 ? edgeScrollDelta : -edgeScrollDelta);" +
            "}" +
            "function updateEdgeScrollFromPointer(x, y) {" +
            "    if (active || chromePanelOpen) {" +
            "        stopEdgeScroll();" +
            "        edgePointerSeen = false;" +
            "        bottomEdgeRepeatCount = 0;" +
            "        return;" +
            "    }" +
            "    var h = viewportHeight();" +
            "    if (h <= bottomEdgeScrollBand * 2) {" +
            "        stopEdgeScroll();" +
            "        edgePointerSeen = false;" +
            "        bottomEdgeRepeatCount = 0;" +
            "        return;" +
            "    }" +
            "    var pointerY = clamp(y | 0, 0, Math.max(0, h - 1));" +
            "    if (!edgePointerSeen) {" +
            "        edgePointerSeen = true;" +
            "        lastEdgePointerY = pointerY;" +
            "        return;" +
            "    }" +
            "    if (pointerY >= h - bottomEdgeScrollBand) {" +
            "        var movingDown = pointerY > lastEdgePointerY;" +
            "        var sameBottomEdge = pointerY === lastEdgePointerY;" +
            "        if (movingDown) {" +
            "            bottomEdgeRepeatCount = 0;" +
            "            startBottomEdgeScroll();" +
            "        } else if (sameBottomEdge) {" +
            "            var now = new Date().getTime();" +
            "            if (now - lastBottomEdgeRepeatAt > edgeRepeatWindowMs) bottomEdgeRepeatCount = 0;" +
            "            lastBottomEdgeRepeatAt = now;" +
            "            bottomEdgeRepeatCount += 1;" +
            "            if (bottomEdgeRepeatCount >= 2) startBottomEdgeScroll();" +
            "        }" +
            "    } else {" +
            "        bottomEdgeRepeatCount = 0;" +
            "        if (edgeScrollDirection < 0) stopEdgeScroll();" +
            "    }" +
            "    lastEdgePointerY = pointerY;" +
            "}" +
            "function pumpWheel() {" +
            "    pumpTimer = null;" +
            "    if (Math.abs(pendingDelta) < sendThreshold) return;" +
            "    var direction = pendingDelta < 0 ? -1 : 1;" +
            "    var chunk = direction * Math.min(Math.abs(pendingDelta), maxDeltaPerEvent);" +
            "    pendingDelta -= chunk;" +
            "    sendWheel(lastX, lastY, chunk);" +
            "    if (active || Math.abs(pendingDelta) >= sendThreshold) scheduleWheelPump();" +
            "}" +
            "function scheduleWheelPump() {" +
            "    if (pumpTimer !== null) return;" +
            "    pumpTimer = setTimeout(pumpWheel, pumpInterval);" +
            "}" +
            "function firstTouch(event) {" +
            "    if (!event.touches || event.touches.length !== 1) return null;" +
            "    return event.touches[0];" +
            "}" +
            "function handlePointerMove(event) {" +
            "    if (!event) event = window.event;" +
            "    if (!event) return;" +
            "    var stamp = typeof event.timeStamp === 'number' ? event.timeStamp : 0;" +
            "    if (stamp !== 0 && stamp === lastHandledMouseMoveAt) return;" +
            "    lastHandledMouseMoveAt = stamp;" +
            "    if (chromePanelOpen) {" +
            "        stopEdgeScroll();" +
            "        updateChromePanelPointer(event.clientY | 0);" +
            "        return;" +
            "    }" +
            "    var x = event.clientX | 0;" +
            "    var y = event.clientY | 0;" +
            "    updateEdgeScrollFromPointer(x, y);" +
            "    updateChromeHotZone(x, y);" +
            "}" +
            "var previousOnMouseMove = document.onmousemove;" +
            "document.onmousemove = function(event) {" +
            "    if (previousOnMouseMove) previousOnMouseMove.call(document, event || window.event);" +
            "    handlePointerMove(event || window.event);" +
            "};" +
            "document.addEventListener('mousemove', handlePointerMove, true);" +
            "document.addEventListener('mousedown', activateChromeFromPointer, true);" +
            "document.addEventListener('click', activateChromeFromPointer, true);" +
            "document.addEventListener('touchstart', function(event) {" +
            "    stopEdgeScroll();" +
            "    var touch = firstTouch(event);" +
            "    if (!touch) {" +
            "        active = false;" +
            "        return;" +
            "    }" +
            "    active = true;" +
            "    pendingDelta = 0;" +
            "    touchMode = '';" +
            "    dragStarted = false;" +
            "    lastX = touch.clientX | 0;" +
            "    lastY = touch.clientY | 0;" +
            "    touchStartX = lastX;" +
            "    touchStartY = lastY;" +
            "}, true);" +
            "document.addEventListener('touchmove', function(event) {" +
            "    var touch = firstTouch(event);" +
            "    if (!active || !touch) return;" +
            "    var x = touch.clientX | 0;" +
            "    var y = touch.clientY | 0;" +
            "    var totalDx = x - touchStartX;" +
            "    var totalDy = y - touchStartY;" +
            "    var dy = y - lastY;" +
            "    if (touchMode === '' && (Math.abs(totalDx) >= dragThreshold || Math.abs(totalDy) >= dragThreshold)) {" +
            "        touchMode = Math.abs(totalDx) > Math.abs(totalDy) * 1.2 ? 'drag' : 'scroll';" +
            "        if (touchMode === 'drag') startTouchDrag(touchStartX, touchStartY);" +
            "    }" +
            "    if (touchMode === 'drag') {" +
            "        sendMouseMove(x, y);" +
            "    } else {" +
            "        pendingDelta += dy * deltaScale;" +
            "        scheduleWheelPump();" +
            "    }" +
            "    lastX = x;" +
            "    lastY = y;" +
            "    stopEvent(event);" +
            "}, true);" +
            "document.addEventListener('touchend', function(event) {" +
            "    if (touchMode === 'drag') finishTouchDrag(lastX, lastY);" +
            "    active = false;" +
            "    scheduleWheelPump();" +
            "    touchMode = '';" +
            "}, true);" +
            "document.addEventListener('touchcancel', function(event) {" +
            "    if (touchMode === 'drag') finishTouchDrag(lastX, lastY);" +
            "    pendingDelta = 0;" +
            "    active = false;" +
            "    touchMode = '';" +
            "}, true);" +
            "})();"
        );
    }

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        preferredWidth: Infinity
        preferredHeight: Infinity

        layout: StackLayout {
            orientation: LayoutOrientation.TopToBottom
        }

        Container {
            id: topChrome

            horizontalAlignment: HorizontalAlignment.Fill
            preferredWidth: Infinity
            preferredHeight: page.topChromeHeight
            minHeight: page.topChromeHeight
            maxHeight: page.topChromeHeight
            clipContentToBounds: true

            layout: DockLayout {
            }

            WebView {
                id: chromeView

                visible: page.chromeMode !== "korean"
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                preferredWidth: Infinity
                preferredHeight: page.topChromeHeight
                minHeight: page.topChromeHeight
                maxHeight: page.topChromeHeight
                url: "local:///assets/chrome/index.html"

                contextMenuHandler: ContextMenuHandler {
                    onPopulating: {
                        event.abort();
                    }
                }

                onLoadingChanged: {
                    if (!chromeView.loading) {
                        page.chromeViewLoaded = true;
                        page.syncChromeView(page.chromeMode === "editing", page.chromeMode === "editing");
                        if (page.chromeMode === "collapsed") {
                            browserView.requestFocus();
                        }
                    }
                }

                onMessageReceived: {
                    page.handleChromeMessage(message.data);
                }
            }

            Container {
                visible: page.chromeMode === "korean"
                horizontalAlignment: HorizontalAlignment.Fill
                preferredWidth: Infinity
                preferredHeight: page.addressPanelHeight
                leftPadding: 8
                rightPadding: 8
                background: Color.create("#202020")

                layout: StackLayout {
                    orientation: LayoutOrientation.LeftToRight
                }

                WebView {
                    id: koreanInputView

                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Center
                    preferredWidth: Infinity
                    preferredHeight: 58
                    minHeight: 58
                    maxHeight: 58
                    url: "local:///assets/input_panel.html#korean"
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1
                    }

                    contextMenuHandler: ContextMenuHandler {
                        onPopulating: {
                            event.abort();
                        }
                    }

                    onLoadingChanged: {
                        if (!koreanInputView.loading) {
                            page.koreanInputLoaded = true;
                            page.updateKoreanInput(page.chromeMode === "korean");
                        }
                    }

                    onNavigationRequested: {
                        page.handleInputPanelNavigation(request);
                    }

                    onMessageReceived: {
                        page.handleInputPanelMessage(message.data);
                    }
                }

            }
        }

        WebView {
            id: browserView

            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            preferredWidth: Infinity
            preferredHeight: Infinity
            minHeight: 1
            url: page.currentUrl
            copyLinkAction.enabled: false
            openLinkInNewTabAction.enabled: false
            shareLinkAction.enabled: false
            saveImageAction.enabled: false
            shareImageAction.enabled: false
            shareTextAction.enabled: false
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }

            contextMenuHandler: ContextMenuHandler {
                onPopulating: {
                    event.abort();
                }
            }

            onLoadingChanged: {
                page.loading = browserView.loading;
                if (!browserView.loading) {
                    page.installTouchWheelSupport();
                    browserView.requestFocus();
                    if (page.loadingProgress >= 100) {
                        page.navigationActive = false;
                    }
                }
            }

            onLoadProgressChanged: {
                page.loadingProgress = Math.max(1, loadProgress);
                page.navigationActive = loadProgress < 100;
                if (loadProgress >= 10) {
                    page.installTouchWheelSupport();
                }
            }

            onUrlChanged: {
                var rawUrl = url.toString();
                page.currentUrl = rawUrl;
                if (rawUrl.indexOf(page.normalizeServerAddress(page.defaultUrl)) !== 0) {
                    page.displayUrl = page.normalizeDisplayAddress(rawUrl);
                    if (page.chromeMode !== "editing" && page.chromeMode !== "korean") {
                        page.addressEditDraft = page.displayUrl;
                    }
                }
            }

            onMessageReceived: {
                if (message.data === "chrome-active") {
                    page.showActiveTab();
                } else if (message.data === "chrome-collapsed") {
                    page.collapseTopChrome();
                } else if (message.data === "chrome-expand") {
                    page.expandChrome();
                } else if (message.data === "chrome-editing") {
                    page.lockAddressEditingFromChrome();
                } else if (message.data === "chrome-panel-left") {
                    if (page.chromeMode === "expanded") {
                        page.collapseTopChrome();
                    }
                }
            }
        }

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            preferredWidth: Infinity
            visible: page.navigationActive && page.loadingProgress < 100
            rightPadding: 8
            bottomPadding: 6
            leftPadding: 8

            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }

            ProgressIndicator {
                fromValue: 0
                toValue: 100
                value: page.loadingProgress
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1
                }
            }

            ActivityIndicator {
                running: page.navigationActive && page.loadingProgress < 100
                preferredWidth: 48
            }
        }
    }
}
