# App Store 提出資料（バージョン 3.3）

App Store Connect に入力する文面です。`▼` の下がそのまま貼り付ける文面です。3.2 以前の文面は Git の履歴にあります。

- バンドルID: `CHIA.myakuari`（ウィジェットは `CHIA.myakuari.widget`、App Group は `group.CHIA.myakuari`）
- 対象: iPhone、18歳以上
- アプリの言語: 日本語、英語、簡体字、繁体字、韓国語、スペイン語、ポルトガル語（ブラジル）。ストアのスペイン語は、メキシコとスペインの2つに登録する

## 1. 提出の順番

1. 3.2 がまだ審査待ちなら取り下げ、版番号を 3.3 に変える（3.2 の内容はすべて 3.3 に入っている）
2. 名前、文面、スクリーンショット、課金の表示名を、増えた言語の分も登録する
3. ビルド 3.3 (3) を選び、課金と評価のリセットの設定が残っていることを確かめて、審査に提出する
4. プロキシを本番に反映する（反映するまで、増えた3言語の判決文と投票ページは英語になる）

年齢制限と「App のプライバシー」は 3.1 の提出時から変わりません。

スクリーンショットは `screenshots/<言語>/`（6.9インチ）と `screenshots-6.3/<言語>/`。番号順に登録します。
撮り直すときは `-shot trial|verdict|evidence|cases|home` で各画面を出し（`jury` は `tools/make_jury_shot.py` で投票ページを見本の内容で描画）、`screenshots-raw/` に置いてから `tools/make_screenshots.py` を実行します。

## 2. 文面

検索対策（ASO）の考え方:

- 検索に使われるのは名前、サブタイトル、キーワード欄。同じ言葉を重ねて入れない（説明文は使われない）
- 名前の「恋愛診断」「戀愛測驗」は外さない。2026-12-26 の時点で、台湾の「戀愛測驗」は3位、日本の「脈あり」は6位
- 同じ日の順位: 日本「脈なし」12位、「片思い 診断」62位、「トーク分析」71位、「トーク 診断」78位。「恋愛診断」「恋愛相談」「片思い」「既読無視」は200位以内になし。米国は調べた語すべてで圏外
- 「無料」「free」などの価格の表記は、スクリーンショット（写り込むアプリ画面も含む）、名前、サブタイトル、プロモーション用テキストに入れない。書いてよいのは説明だけ（2026-12-30 にガイドライン 2.3.7 で却下）
- 他社の商標（LINE など）と、アプリにない機能（占いなど）は入れない

### 日本語

▼ 名前
```
脈ありAIジャッジ - 恋愛診断・トーク分析
```

▼ サブタイトル
```
好きな人は脈なし？片思いの恋愛相談・返信サポート
```

▼ プロモーション用テキスト
```
その返信、脈あり？脈なし？ 気になる人とのトークをAIの弁護側と検察側が分析し、裁判長が脈あり度を言い渡します。友だちにも投票してもらえます。
```

▼ 説明
```
「了解！」のひとことは、脈ありか、脈なしか。

脈ありAIジャッジは、気になる人とのトークを証拠に、AIが恋を審理するアプリです。都合のいい解釈と厳しい解釈の両方を、実際の発言を引用して見せます。

【こんなときに】
・返信はくれるけれど、脈ありなのか社交辞令なのか分からない
・既読無視が続いて、次に何を送ればいいか迷っている
・片思いの相談をしたいけれど、友だちには話しにくい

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
相性,心理,テスト,告白,既読,未読,無視,スクショ,気持ち,本音,好意,両思い,片想い,恋人,彼氏,彼女,デート,メッセージ,チャット,会話,曖昧,好き避け,マッチング,婚活,判定,相手,男心,女心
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
・韓国語、スペイン語、ポルトガル語に対応しました
・対象を18歳以上に変更しました
```

### English

▼ 名前
```
Love Signal AI - Crush Check
```

▼ サブタイトル
```
Mixed signals? Chat analyzer
```

▼ プロモーション用テキスト
```
Into you, or just being nice? Two AI lawyers argue over your chat, quoting what was actually said, and the judge scores the interest. Friends can vote too.
```

▼ 説明
```
Is "haha sure!" a yes or a no?

Love Signal AI puts your crush on trial. Submit a chat as evidence, and see both the hopeful reading and the tough one, each backed by what was actually said.

WHEN TO USE IT
• They reply, but you can't tell interest from politeness
• You've been left on read and don't know what to send next
• You want a second opinion on those mixed signals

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
test,text,message,does,he,she,like,me,guy,relationship,dating,flirt,reply,situationship,advice,rizz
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
• Now also in Korean, Spanish and Portuguese
• The app is now for ages 18 and up
```

### 简体中文

▼ 名前
```
恋爱信号AI判定 - 恋爱测试·聊天分析
```

▼ サブタイトル
```
暧昧对象喜欢我吗？截图判断好感度
```

▼ プロモーション用テキスト
```
TA的回复，是有戏还是没戏？AI辩护方与控方分析你们的聊天，由审判长判断好感度。还能邀请朋友投票。
```

▼ 説明
```
一句“好的！”，到底是有戏还是没戏？

提交你和TA的聊天作为证据，让AI审理这段暧昧。乐观的解读和严格的解读，都会引用真实发言给你看。

【适合这些时候】
・对方会回复，却分不清是喜欢还是客气
・被已读不回，不知道接下来该发什么
・想聊聊这段暗恋，又不好意思跟朋友说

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
暗恋,单恋,心动,表白,告白,回复,消息,对话,情感,感情,咨询,心理,约会,情侣,男友,女友,交友,关系,爱情,已读不回,冷淡,追求,脱单,法庭,朋友,投票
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
・新增韩语、西班牙语和葡萄牙语
・适用对象调整为18岁及以上
```

### 繁體中文

▼ 名前
```
戀愛訊號AI判定 - 戀愛測驗・聊天分析
```

▼ サブタイトル
```
曖昧對象喜歡我嗎？截圖判斷好感度
```

▼ プロモーション用テキスト
```
對方的回覆，是有戲還是沒戲？AI辯護方與檢方分析你們的聊天，由審判長判斷好感度。還能邀請朋友投票。
```

▼ 説明
```
一句「好喔！」，到底是有戲還是沒戲？

提交你和對方的聊天作為證據，讓AI審理這段曖昧。樂觀的解讀和嚴格的解讀，都會引用真實發言給你看。

【適合這些時候】
・對方會回覆，卻分不清是喜歡還是客氣
・被已讀不回，不知道接下來該傳什麼
・想聊聊這段暗戀，又不好意思跟朋友說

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
暗戀,單戀,心動,告白,回覆,訊息,對話,感情,諮詢,心理,約會,情侶,男友,女友,交友,關係,愛情,已讀不回,冷淡,追求,脫單,法庭,朋友,投票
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
・新增韓文、西班牙文和葡萄牙文
・適用對象調整為18歲以上
```

### 한국어

▼ 名前
```
썸 판결 AI - 연애 대화 분석·호감도 테스트
```

▼ サブタイトル
```
짝사랑 상대의 속마음은? 답장 추천·연애 상담
```

▼ プロモーション用テキスト
```
그 답장, 썸일까 예의일까? AI 변호인과 검사가 대화를 분석하고 판사가 호감도를 선고해요. 친구에게 투표도 받을 수 있어요.
```

▼ 説明
```
“ㅋㅋ 그래!”는 호감일까요, 예의일까요?

썸 판결 AI는 마음에 둔 사람과의 대화를 증거로 AI가 썸을 재판하는 앱이에요. 희망적인 해석과 냉정한 해석을 모두 실제 메시지를 인용해 보여 드려요.

【이럴 때 써 보세요】
・답장은 오는데 호감인지 예의인지 모르겠을 때
・읽씹이 이어져서 다음에 뭘 보내야 할지 고민될 때
・짝사랑 상담을 하고 싶은데 친구에게 말하기 어려울 때

【사랑의 법정】
・대화 캡처를 고르거나 텍스트를 붙여넣기만 하면 끝
・변호인(호감파)과 검사(신중파)가 증거를 두고 맞붙어요
・판사가 호감도와 이유, 결정적 증거를 알려 줘요
・다음 한 걸음과 바로 보낼 수 있는 답장도 제안해요
・판단할 내용이 부족하면 ‘증거 불충분’이라고 솔직하게 말해요

【사건 기록과 재심】
・상대별로 판결을 기록
・새 대화를 더해 재심하면 호감도 변화가 보여요
・홈 화면 위젯 지원

【친구 배심원】
・링크를 보내면 친구가 앱 없이 투표할 수 있어요
・공개되는 건 AI 요약뿐. 7일 뒤 사라지고 언제든 내릴 수 있어요

【요금】
・매일 1회 무료. 판결과 이유를 모두 볼 수 있어요
・더 하고 싶다면 광고를 보고 1회 추가하거나 재판 이용권 5회(1회 결제)를 구매하세요
・전담 변호인(월간 자동 갱신)은 광고 없이 하루 20회까지
・실패한 재판은 횟수가 줄지 않아요

【개인정보】
・사랑의 법정에서는 캡처를 기기 안에서 글자로 바꾸며 이미지는 보내지 않아요
・확인한 글자와 추가 설명만 판결을 위해 Google의 AI(Gemini)로 보내요. 사진 판정에서는 선택한 사진을 보내요
・등록한 이름과 전화번호는 보내기 전에 자동으로 가려요
・사건 기록은 기기 안에 저장돼요

【안내】
만 18세 이상을 위한 앱이에요. AI의 판정은 재미와 참고용이며 상대의 마음을 보장하지 않아요.

전담 변호인은 매월 자동으로 갱신돼요. 기간이 끝나기 24시간 전까지 해지하지 않으면 갱신되며, App Store 계정 설정에서 언제든 해지할 수 있어요.

이용 약관: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

▼ キーワード
```
그린라이트,톡,캡처,메시지,고백,읽씹,안읽씹,심리,궁합,커플,소개팅,썸남,썸녀,남사친,여사친,데이트,밀당,연락,연애코치,관계,남자친구,여자친구,고민,텍스트,재판,배심원,투표
```

▼ このバージョンの最新情報
```
사랑의 법정이 열렸어요.

・AI 변호인과 검사가 대화 속 메시지를 증거로 맞붙어요
・판사가 근거와 다음 한 걸음을 담아 호감도를 선고해요
・캡처는 기기 안에서 읽고 이미지는 보내지 않아요
・사건 기록과 재심으로 호감도 변화를 볼 수 있어요
・친구를 배심원으로 초대해 투표를 받을 수 있어요
・한국어를 지원해요
・만 18세 이상 대상으로 바뀌었어요
```

### Español (México)

▼ 名前
```
Señal de Amor IA: ¿Le gusto?
```

▼ サブタイトル
```
Test de crush: analiza tu chat
```

▼ プロモーション用テキスト
```
¿Le gustas o solo es amable? Dos abogados de IA debaten tu chat citando lo que se dijo, y el tribunal mide el interés. Tus amigos también pueden votar.
```

▼ 説明
```
¿Un «jaja, sí» es interés o pura cortesía?

Señal de Amor IA lleva a tu crush a juicio. Presenta un chat como prueba y mira las dos lecturas, la optimista y la dura, siempre con citas de lo que de verdad se dijo.

CUÁNDO USARLA
• Te responde, pero no sabes si le gustas o solo es amable
• Te dejó en visto y no sabes qué escribir después
• Quieres una segunda opinión sobre esas señales mixtas

JUZGADO DEL AMOR
• Elige capturas del chat o pega el texto
• La defensa dice que le gustas. La fiscalía dice que no tan rápido
• El tribunal da un nivel de interés, los motivos y la prueba decisiva
• Recibes un próximo paso y una respuesta lista para enviar
• Si no hay suficiente información, te lo decimos

CASOS
• Guarda los veredictos de cada persona
• Añade mensajes nuevos y reabre el caso para ver cómo cambian las señales
• Incluye widget para la pantalla de inicio

JURADO DE AMIGOS
• Envía un enlace y tus amigos votan sin la app
• Solo se comparte un resumen de la IA. Desaparece a los 7 días y puedes retirarlo cuando quieras

PRECIOS
• Un juicio gratis al día, con el veredicto completo y los motivos
• ¿Quieres más? Mira un anuncio para ganar uno, o compra 5 juicios (pago único)
• Abogado Personal (plan mensual con renovación automática): sin anuncios y hasta 20 juicios al día
• Un juicio fallido nunca se descuenta

PRIVACIDAD
• En el Juzgado del Amor, las capturas se convierten en texto en tu dispositivo. Las imágenes no se envían
• Solo el texto que confirmas y tu nota se envían a la IA de Google (Gemini) para crear el veredicto. En el modo foto se envían las fotos que elijas
• Los nombres que indiques y los teléfonos se ocultan antes de enviar
• Los casos se quedan en tu dispositivo

TEN EN CUENTA
Para mayores de 18 años. Los veredictos son para entretenimiento y referencia, y no garantizan lo que siente la otra persona.

Abogado Personal se renueva cada mes salvo que canceles al menos 24 horas antes de que termine el periodo. Puedes cancelar cuando quieras en los ajustes de tu cuenta del App Store.

Términos de uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

▼ キーワード
```
señales,conversación,mensajes,interés,ligar,coqueteo,citas,pareja,relación,novio,novia,consejos
```

▼ このバージョンの最新情報
```
Se abre el Juzgado del Amor.

• Dos abogados de IA debaten tu chat con mensajes reales como prueba
• El tribunal da un nivel de interés, los motivos y tu próximo paso
• Las capturas se leen en tu dispositivo y las imágenes no se envían
• Los casos y las reaperturas muestran cómo cambian las señales
• Invita a tus amigos al jurado para que voten
• Ahora en español
• La app es ahora para mayores de 18 años
```

### Español (España)

▼ 名前
```
Señal de Amor IA: ¿Le gusto?
```

▼ サブタイトル
```
Test de crush: analiza tu chat
```

▼ プロモーション用テキスト
```
¿Le gustas o solo es amable? Dos abogados de IA debaten tu chat citando lo que se dijo, y el tribunal mide el interés. Tus amigos también pueden votar.
```

▼ 説明
```
¿Un «jaja, sí» es interés o pura cortesía?

Señal de Amor IA lleva a tu crush a juicio. Presenta un chat como prueba y mira las dos lecturas, la optimista y la dura, siempre con citas de lo que de verdad se dijo.

CUÁNDO USARLA
• Te responde, pero no sabes si le gustas o solo es amable
• Te dejó en visto y no sabes qué escribir después
• Quieres una segunda opinión sobre esas señales mixtas

JUZGADO DEL AMOR
• Elige capturas del chat o pega el texto
• La defensa dice que le gustas. La fiscalía dice que no tan rápido
• El tribunal da un nivel de interés, los motivos y la prueba decisiva
• Recibes un próximo paso y una respuesta lista para enviar
• Si no hay suficiente información, te lo decimos

CASOS
• Guarda los veredictos de cada persona
• Añade mensajes nuevos y reabre el caso para ver cómo cambian las señales
• Incluye widget para la pantalla de inicio

JURADO DE AMIGOS
• Envía un enlace y tus amigos votan sin la app
• Solo se comparte un resumen de la IA. Desaparece a los 7 días y puedes retirarlo cuando quieras

PRECIOS
• Un juicio gratis al día, con el veredicto completo y los motivos
• ¿Quieres más? Mira un anuncio para ganar uno, o compra 5 juicios (pago único)
• Abogado Personal (plan mensual con renovación automática): sin anuncios y hasta 20 juicios al día
• Un juicio fallido nunca se descuenta

PRIVACIDAD
• En el Juzgado del Amor, las capturas se convierten en texto en tu dispositivo. Las imágenes no se envían
• Solo el texto que confirmas y tu nota se envían a la IA de Google (Gemini) para crear el veredicto. En el modo foto se envían las fotos que elijas
• Los nombres que indiques y los teléfonos se ocultan antes de enviar
• Los casos se quedan en tu dispositivo

TEN EN CUENTA
Para mayores de 18 años. Los veredictos son para entretenimiento y referencia, y no garantizan lo que siente la otra persona.

Abogado Personal se renueva cada mes salvo que canceles al menos 24 horas antes de que termine el periodo. Puedes cancelar cuando quieras en los ajustes de tu cuenta del App Store.

Términos de uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

▼ キーワード
```
señales,conversación,mensajes,interés,ligar,tonteo,ligue,mola,quedar,citas,pareja,relación,novio
```

▼ このバージョンの最新情報
```
Se abre el Juzgado del Amor.

• Dos abogados de IA debaten tu chat con mensajes reales como prueba
• El tribunal da un nivel de interés, los motivos y tu próximo paso
• Las capturas se leen en tu dispositivo y las imágenes no se envían
• Los casos y las reaperturas muestran cómo cambian las señales
• Invita a tus amigos al jurado para que voten
• Ahora en español
• La app es ahora para mayores de 18 años
```

### Português (Brasil)

▼ 名前
```
Sinal de Amor: Gosta de Mim?
```

▼ サブタイトル
```
IA analisa conversa do crush
```

▼ プロモーション用テキスト
```
Interesse ou só educação? Dois advogados de IA debatem a conversa citando o que foi dito, e o tribunal mede o interesse. Seus amigos também podem votar.
```

▼ 説明
```
Um “haha, bora!” é interesse ou só educação?

O Sinal de Amor leva seu crush a julgamento. Envie uma conversa como prova e veja as duas leituras, a otimista e a dura, sempre com trechos do que foi dito de verdade.

QUANDO USAR
• A pessoa responde, mas você não sabe se é interesse ou educação
• Você ficou no vácuo e não sabe o que mandar depois
• Você quer uma segunda opinião sobre esses sinais confusos

TRIBUNAL DO AMOR
• Escolha prints da conversa ou cole o texto
• A defesa diz que tem interesse. A acusação pede calma
• O tribunal dá o nível de interesse, os motivos e a prova decisiva
• Você recebe um próximo passo e uma resposta pronta para enviar
• Se não houver informação suficiente, a gente avisa

CASOS
• Guarde os veredictos de cada pessoa
• Adicione novas mensagens e reabra o caso para ver como os sinais mudam
• Inclui widget para a Tela de Início

JÚRI DOS AMIGOS
• Envie um link e os amigos votam sem o app
• Só um resumo da IA é compartilhado. Ele some em 7 dias e você pode tirá-lo do ar quando quiser

PREÇOS
• Um julgamento grátis por dia, com veredicto completo e motivos
• Quer mais? Veja um anúncio para ganhar um, ou compre 5 julgamentos (compra única)
• Advogado Particular (plano mensal com renovação automática): sem anúncios e até 20 julgamentos por dia
• Julgamento com falha nunca é descontado

PRIVACIDADE
• No Tribunal do Amor, os prints viram texto no seu aparelho. As imagens não são enviadas
• Só o texto que você confirma e sua observação são enviados à IA do Google (Gemini) para criar o veredicto. No modo foto, as fotos escolhidas são enviadas
• Os nomes que você indicar e os telefones são ocultados antes do envio
• Os casos ficam no seu aparelho

ATENÇÃO
Para maiores de 18 anos. Os veredictos são para diversão e referência e não garantem o que a outra pessoa sente.

O Advogado Particular é renovado todo mês, a menos que você cancele pelo menos 24 horas antes do fim do período. Você pode cancelar quando quiser nos ajustes da sua conta da App Store.

Termos de uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

▼ キーワード
```
teste,ele,ela,paquera,flerte,mensagem,relacionamento,interesse,namoro,ficante,print,resposta,sinais
```

▼ このバージョンの最新情報
```
O Tribunal do Amor está aberto.

• Dois advogados de IA debatem a conversa usando mensagens reais como prova
• O tribunal dá o nível de interesse, os motivos e o próximo passo
• Os prints são lidos no seu aparelho e as imagens não são enviadas
• Casos e reaberturas mostram como os sinais mudam
• Convide os amigos para votar no júri
• Agora em português
• O app agora é para maiores de 18 anos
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
| 한국어 | 재판 이용권 5회 / 1회 결제로 기한 없이 5회 재판할 수 있어요 | 전담 변호인 (월간) / 광고 없이 하루 20회까지 재판할 수 있어요 |
| Español | 5 juicios / Pago único. 5 juicios sin caducidad | Abogado Personal / Sin anuncios y hasta 20 juicios al día |
| Português | 5 julgamentos / Compra única. 5 julgamentos sem validade | Advogado Particular / Sem anúncios e até 20 julgamentos/dia |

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

NEW IN 3.3: the app is now also available in Korean, Spanish and Brazilian Portuguese. Pasted chat exports that start with a date and time are read correctly. No new data is collected and no features were removed.

ADS: in the EEA, the UK and Switzerland, Google's consent form (User Messaging Platform) appears at launch before any ad is requested, and "Ad privacy choices" appears in Settings. The app does not use the App Tracking Transparency prompt or the IDFA.

IN-APP PURCHASES: "Get more trials" on the evidence screen, or Settings (gear icon). 5 Trial Tickets is a consumable. Personal Attorney is a monthly auto-renewable subscription (no ads, up to 20 trials a day). One free trial a day needs no purchase. A rewarded ad gives one extra trial.
```
