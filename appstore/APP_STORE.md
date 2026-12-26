# App Store 提出資料（バージョン 3.2）

App Store Connect に入力する文面です。`▼` の下がそのまま貼り付ける文面です。3.1 以前の文面は Git の履歴にあります。

- バンドルID: `CHIA.myakuari`（ウィジェットは `CHIA.myakuari.widget`、App Group は `group.CHIA.myakuari`）
- 対象: iPhone、18歳以上

## 1. 提出の順番

1. プロキシ（投票ページ）を本番に反映し、投票と画像の表示を確認する
2. `docs/` を公開し、プライバシーポリシーが新しくなったことを確認する
3. App Store Connect で 3.1 を審査から取り下げ、版番号を 3.2 に変える（3.1 は公開しない）
4. 「このバージョンの最新情報」（4言語）と審査メモを差し替える。最新情報は、2.0 から更新する人に向けて書く
5. ビルド 3.2 (2) を選び、課金2件と評価のリセットの設定が残っていることを確かめて、審査に提出する

課金、年齢制限、「App のプライバシー」は 3.1 の提出時から変わりません。

スクリーンショットは `screenshots/<言語>/`（6.9インチ）と `screenshots-6.3/<言語>/`。番号順に登録します。
撮り直すときは `-shot trial|verdict|evidence|cases|home` で各画面を出し、`screenshots-raw/` に置いてから `tools/make_screenshots.py` を実行します。

## 2. 文面

### 日本語

▼ 名前
```
脈ありAIジャッジ - トーク分析
```

▼ サブタイトル
```
トークを証拠に、AIが恋を審理
```

▼ プロモーション用テキスト
```
AIの弁護側と検察側が、あなたと気になる人のトークをめぐって対決。実際の発言を根拠に、裁判長が脈あり度を言い渡します。毎日1回は無料。友だちを陪審員に呼べます。
```

▼ 説明
```
「了解！」のひとことは、脈ありか、脈なしか。

脈ありAIジャッジは、気になる人とのトークを証拠に、AIが恋を審理するアプリです。都合のいい解釈と厳しい解釈の両方を、実際の発言を引用して見せます。

【恋の法廷】
・トークのスクショを選ぶか、文章を貼り付けるだけ
・弁護側（脈あり派）と検察側（慎重派）が、証拠をめぐって対決
・裁判長が、脈あり度と理由、決め手になった証拠を言い渡します
・次の一手と、そのまま送れる返信案も届きます
・材料が足りないときは「証拠不十分」と正直に伝えます

【事件簿と再審】
・相手ごとに判決を記録
・新しいトークを足して再審すると、脈の移り変わりが見えます
・ホーム画面のウィジェットにも対応

【友だちの陪審】
・リンクを送ると、友だちがアプリなしで投票できます
・公開するのはAIの要約だけ。7日で消え、いつでも取り下げられます

【料金】
・毎日1回、無料で審理できます。判決も理由もすべて読めます
・もっと審理したいときは、広告を見て1回追加、または審理チケット5回（買い切り）
・専属弁護人（月額・自動更新）は、広告なしで1日20回まで
・失敗したときは回数が減りません

【プライバシー】
・恋の法廷では、スクショを端末の中で文字に変換し、画像は送りません
・確認した文字と補足だけを、判決を作るためにGoogleのAI（Gemini）へ送ります。写真の判定では、選んだ写真を送ります
・登録した名前や電話番号は、送る前に自動で伏せます
・事件簿は端末の中に保存します

【ご注意】
18歳以上の方が対象です。AIの判定は参考としてお楽しみください。相手の気持ちを保証するものではありません。

専属弁護人は1か月ごとに自動更新されます。期間終了の24時間前までに解約しない限り更新されます。解約はApp Storeのアカウント設定から、いつでもできます。

利用規約: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

▼ キーワード
```
恋愛,診断,脈あり,脈なし,AI,片思い,相性,トーク,スクショ,好きな人,恋,告白,返信,既読,心理,恋愛相談,気持ち
```

▼ このバージョンの最新情報
```
「恋の法廷」が開廷しました。

・AIの弁護側と検察側が、トークの発言を証拠に対決します
・裁判長が、根拠と次の一手つきで脈あり度を言い渡します
・恋の法廷では、スクショを端末の中で読み取り、画像は送りません
・相手ごとの事件簿と再審で、脈の変化が見えます
・友だちを陪審員に呼んで、投票してもらえます
・票が届くと、ホームでお知らせします
・判決と点数だけの「ひとことカード」で、相手のことを載せずにシェアできます
・ホーム画面のウィジェットを追加しました
・起動時の全画面広告をなくしました
・対象を18歳以上に変更しました
```

### English

▼ 名前
```
Love Signal AI - Crush Check
```

▼ サブタイトル
```
AI lawyers debate your chats
```

▼ プロモーション用テキスト
```
Two AI lawyers argue over your chat, quoting what was actually said. Then the judge rules on those mixed signals. One free trial a day, and friends can join the jury.
```

▼ 説明
```
Is "haha sure!" a yes or a no?

Love Signal AI puts your crush on trial. Submit a chat as evidence, and see both the hopeful reading and the tough one, each backed by what was actually said.

LOVE COURT
• Pick chat screenshots or paste the text
• The defense says they're into you. The prosecution says not so fast
• The judge gives an interest score, the reasons and the deciding evidence
• Get one next step and a reply you can send
• When there isn't enough to go on, the court says so

CASE FILES
• Keep verdicts for each person
• Add new messages and reopen the case to see how the signals change
• Home Screen widget included

FRIENDS' JURY
• Send a link and friends can vote without the app
• Only an AI summary is shared. It disappears after 7 days, and you can take it down anytime

PRICING
• One free trial every day, with the full verdict and reasons
• Want more? Watch an ad for one extra, or get 5 trial tickets (one-time purchase)
• Personal Attorney (auto-renewing monthly plan) removes ads and allows up to 20 trials a day
• A failed trial is never counted

PRIVACY
• In Love Court, screenshots are turned into text on your device. The images are not sent
• Only the text you confirm and your note are sent to Google's AI (Gemini) to create the verdict. In photo mode, the photos you choose are sent
• Names you list and phone numbers are masked before sending
• Case files stay on your device

PLEASE NOTE
For ages 18 and up. Verdicts are for entertainment and reference, and can't tell you for certain how someone feels.

Personal Attorney renews every month unless you cancel at least 24 hours before the period ends. You can cancel anytime in your App Store account settings.

Terms of Use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

▼ キーワード
```
love,test,mixed signals,relationship,dating,text,message,analyzer,flirt,romance,reply,situationship
```

▼ このバージョンの最新情報
```
Love Court is now in session.

• Two AI lawyers argue over your chat, quoting real messages as evidence
• The judge gives a score, the reasons and your next step
• In Love Court, screenshots are read on your device, and the images are not sent
• Case files and retrials show how the signals change
• Invite friends to the jury and let them vote
• The home screen tells you when new jury votes arrive
• Share a "Just the score" card without revealing anything about your crush
• New Home Screen widget
• No more full-screen ad at launch
• The app is now for ages 18 and up
```

### 简体中文

▼ 名前
```
恋爱信号AI判定 - 聊天分析
```

▼ サブタイトル
```
以聊天为证，AI审理你的恋情
```

▼ プロモーション用テキスト
```
AI辩护方与控方围绕你和TA的聊天当庭对决，以真实发言为依据，由审判长宣布好感度。每天免费1次，还能邀请朋友当陪审员。
```

▼ 説明
```
一句“好的！”，到底是有戏还是没戏？

提交你和TA的聊天作为证据，让AI审理这段暧昧。乐观的解读和严格的解读，都会引用真实发言给你看。

【恋爱法庭】
・选择聊天截图，或直接粘贴文字
・辩护方（有戏派）与控方（谨慎派）围绕证据对决
・审判长宣布好感度、理由和关键证据
・还会给出下一步建议和可以直接发送的回复
・信息不足时，会如实告诉你“证据不足”

【案件簿与重审】
・按对象记录每次判决
・加入新的聊天重审，看见好感度的变化
・支持主屏幕小组件

【朋友陪审团】
・发送链接，朋友无需安装应用即可投票
・只公开AI摘要，7天后删除，也可随时撤回

【价格】
・每天免费审理1次，可查看完整判决和理由
・想要更多：看广告增加1次，或购买5次审理券（一次性购买）
・专属律师（月度，自动续订）：无广告，每天最多20次
・审理失败不会扣除次数

【隐私】
・恋爱法庭中，截图在设备上转换为文字，不会发送图片
・仅将你确认过的文字和补充说明发送给Google的AI（Gemini）用于生成判决。使用照片判定时，会发送所选照片
・登记的名字和电话号码会在发送前自动隐藏
・案件簿保存在设备上

【注意】
面向18岁及以上用户。AI判定仅供娱乐和参考，不能保证对方的真实想法。

专属律师每月自动续订，除非在到期前至少24小时取消。可随时在App Store账户设置中取消。

使用条款：https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

▼ キーワード
```
恋爱,测试,暧昧,暗恋,喜欢,聊天,截图,分析,好感度,情感,告白,回复,约会,情侣,心理,AI,恋爱咨询
```

▼ このバージョンの最新情報
```
“恋爱法庭”正式开庭。

・AI辩护方与控方以聊天发言为证据当庭对决
・审判长宣布好感度，并给出理由和下一步建议
・恋爱法庭中，截图在设备上识别，不会发送图片
・通过案件簿和重审，看见好感度的变化
・邀请朋友当陪审员投票
・收到新的陪审票时，首页会提醒你
・用“只看结果”卡片分享，不会透露对方的任何信息
・新增主屏幕小组件
・取消启动时的全屏广告
・适用对象调整为18岁及以上
```

### 繁體中文

▼ 名前
```
戀愛訊號AI判定 - 聊天分析
```

▼ サブタイトル
```
以聊天為證，AI審理你的戀情
```

▼ プロモーション用テキスト
```
AI辯護方與檢方圍繞你和對方的聊天當庭對決，以真實發言為依據，由審判長宣布好感度。每天免費1次，還能邀請朋友當陪審員。
```

▼ 説明
```
一句「好喔！」，到底是有戲還是沒戲？

提交你和對方的聊天作為證據，讓AI審理這段曖昧。樂觀的解讀和嚴格的解讀，都會引用真實發言給你看。

【戀愛法庭】
・選擇聊天截圖，或直接貼上文字
・辯護方（有戲派）與檢方（謹慎派）圍繞證據對決
・審判長宣布好感度、理由和關鍵證據
・還會給出下一步建議和可以直接傳送的回覆
・資訊不足時，會如實告訴你「證據不足」

【案件簿與重審】
・依對象記錄每次判決
・加入新的聊天重審，看見好感度的變化
・支援主畫面小工具

【朋友陪審團】
・傳送連結，朋友不用安裝App就能投票
・只公開AI摘要，7天後刪除，也可隨時撤回

【價格】
・每天免費審理1次，可查看完整判決和理由
・想要更多：看廣告增加1次，或購買5次審理券（一次性購買）
・專屬律師（月付，自動續訂）：無廣告，每天最多20次
・審理失敗不會扣除次數

【隱私】
・戀愛法庭中，截圖在裝置上轉換為文字，不會傳送圖片
・僅將你確認過的文字和補充說明傳送給Google的AI（Gemini）用於產生判決。使用照片判定時，會傳送所選照片
・登記的名字和電話號碼會在傳送前自動隱藏
・案件簿保存在裝置上

【注意】
適用對象為18歲以上。AI判定僅供娛樂和參考，不能保證對方的真實想法。

專屬律師每月自動續訂，除非在到期前至少24小時取消。可隨時在App Store帳號設定中取消。

使用條款：https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

▼ キーワード
```
戀愛,測試,曖昧,暗戀,喜歡,聊天,截圖,分析,好感度,感情,告白,回覆,約會,情侶,心理,AI,戀愛諮詢
```

▼ このバージョンの最新情報
```
「戀愛法庭」正式開庭。

・AI辯護方與檢方以聊天發言為證據當庭對決
・審判長宣布好感度，並給出理由和下一步建議
・戀愛法庭中，截圖在裝置上辨識，不會傳送圖片
・透過案件簿和重審，看見好感度的變化
・邀請朋友當陪審員投票
・收到新的陪審票時，首頁會提醒你
・用「只看結果」卡片分享，不會透露對方的任何資訊
・新增主畫面小工具
・取消啟動時的全螢幕廣告
・適用對象調整為18歲以上
```

## 3. 課金アイテム

| 種類 | 製品ID | 日本の価格 |
|---|---|---|
| 消耗型 | `CHIA.myakuari.tickets5` | 300円 |
| 自動更新サブスクリプション（1か月） | `CHIA.myakuari.pro.monthly`（グループ `Personal Attorney`） | 580円 |

| 言語 | チケットの表示名 / 説明 | 月額の表示名 / 説明 |
|---|---|---|
| 日本語 | 審理チケット 5回 / 買い切り。期限なしで5回審理できます | 専属弁護人（月額） / 広告なしで1日20回まで審理できます |
| English | 5 Trial Tickets / One-time purchase. 5 trials, no expiry | Personal Attorney / No ads and up to 20 trials a day |
| 简体中文 | 审理券5次 / 一次性购买，5次审理，永不过期 | 专属律师（月度） / 无广告，每天最多审理20次 |
| 繁體中文 | 審理券5次 / 一次性購買，5次審理，永不過期 | 專屬律師（月付） / 無廣告，每天最多審理20次 |

## 4. App のプライバシー

| データの種類 | 用途 | ユーザーに紐づくか | トラッキング |
|---|---|---|---|
| メールまたはテキストメッセージ（確認したトークの文字） | App の機能 | 紐づかない | しない |
| 写真またはビデオ（写真の判定だけ） | App の機能 | 紐づかない | しない |
| その他のユーザーコンテンツ（補足、投票ページの要約） | App の機能 | 紐づかない | しない |
| デバイス ID、おおよその場所、製品の操作、広告データ（AdMob） | サードパーティ広告、アナリティクス | 紐づく | しない |
| パフォーマンスデータ、その他の診断データ（AdMob） | サードパーティ広告、アナリティクス | 紐づかない | しない |
| クラッシュデータ（AdMob） | アナリティクス | 紐づかない | しない |

広告用 ID の許可（ATT）を求めていないため、トラッキングは「しない」。ATT を入れる場合は見直す。

## 5. App Review へのメモ

▼ メモ
```
No account or sign-in is required. The app is for adults (18+).

FASTEST WAY TO SEE IT
On first launch, tap "Watch a sample trial" on the home screen. It uses a made-up chat, no network and no consent, and shows the full flow: two AI lawyers, then the verdict.

FULL TEST
1. Tap "Submit a chat as evidence", then "Paste text", and paste:
Them: That cafe was so good! When are you free next?
Me: Glad you liked it! Saturday?
Them: I might have plans Saturday. Did you see that movie you mentioned?
Them: We could go next week instead
2. Tap "Add". Check who said what, then tap "Open the court".
3. On first use, a screen asks you to confirm you are 18 or older and explains what is sent to Google's Gemini API. Nothing is sent before you agree.
4. Watch the hearing or skip to the verdict (it can take about 30 seconds to prepare).
5. On the verdict screen, tap "Create a voting page". The exact text to be published is shown first. Friends vote on the web page. "Take the page down" removes it at once.

THIRD-PARTY AI: the text the user confirmed, the optional note and the previous score go to Google's Gemini API through our relay server to create the verdict. Chat screenshots are read on the device with the Vision framework and are not sent. In the separate photo mode, the chosen photos are sent. Our relay server does not store any of this.

VOTING PAGES: contain only an AI-written summary, created by our server with instructions to leave out names and quotes. There is no free-text input, no comments and no user profiles. Pages are not indexed, stop being visible after 7 days, and can be removed by the creator. Our support page explains how anyone can ask for removal.

SAFETY: if a chat shows violence, coercion, self-harm or a minor, the app gives no score or reply. If the other person has clearly said no, it advises stepping back.

NEW IN 3.2: after friends vote, the home screen shows a banner with the number of new votes the next time the app is opened (no push notifications). "Share the verdict" lets the user pick between a card with only the score and a card with the AI summary. Settings has a link to write a review; there is no reward for reviews.

ADS: in the EEA, the UK and Switzerland, Google's consent form (User Messaging Platform) appears at launch before any ad is requested, and "Ad privacy choices" appears in Settings. The app does not use the App Tracking Transparency prompt or the IDFA.

IN-APP PURCHASES: "Get more trials" on the evidence screen, or Settings (gear icon). 5 Trial Tickets is a consumable. Personal Attorney is a monthly auto-renewable subscription (no ads, up to 20 trials a day). One free trial a day needs no purchase. A rewarded ad gives one extra trial.
```
