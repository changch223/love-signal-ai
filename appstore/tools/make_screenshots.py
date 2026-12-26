#!/usr/bin/env python3
"""App Store 用スクリーンショット（6.9インチ 1320x2868 と 6.3インチ 1206x2622）を生成する。

  python3 appstore/tools/make_screenshots.py [作業用ディレクトリ] [言語 ...]

screenshots-raw/<言語>/<画面>.png（シミュレータの素の画面）に見出しと端末枠を付けて
screenshots/<言語>/ と screenshots-6.3/<言語>/ に書き出す。Google Chrome と Pillow が必要。
"""
import html, pathlib, subprocess, sys, tempfile
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[1]
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
W, H = 1320, 2868
SMALL = (1206, 2622)

# 掲載順。検索結果には最初の3枚が並ぶので、「何が分かるか → どう分かるか → どう使うか」にする
SLIDES = ["verdict", "trial", "evidence", "jury", "cases", "home"]
# 見出しと、その下の小さな説明
HEADLINES = {
    "ja": [("その「了解！」、\n脈あり？脈なし？", "トークから、脈あり度をAIが診断"),
           ("弁護側 vs 検察側。\n根拠つきで分析", "実際の発言を引用して対決"),
           ("スクショを\n選ぶだけ", "画像は端末の中で読み取り、送信しません"),
           ("友だちの\n本音も聞ける", "リンクを送るだけ。アプリなしで投票"),
           ("片思いの進展が\nグラフで見える", "新しいトークを足して、もう一度診断"),
           ("毎日1回、\n無料で恋愛診断", "判決も理由も、すべて読めます")],
    "en": [("“haha sure!”\nInto you or not?", "AI scores the interest in your chat"),
           ("Two AI lawyers\nargue your crush", "Every point quotes a real message"),
           ("Just pick a\nchat screenshot", "Read on your device, never uploaded"),
           ("Let your\nfriends vote", "Send a link. No app needed"),
           ("Watch the\nsignals change", "Add new messages and reopen the case"),
           ("One free trial\nevery day", "Full verdict and reasons included")],
    "zh-Hans": [("一句“好的！”\n有戏还是没戏？", "AI从聊天中判断好感度"),
                ("辩护方 vs 控方\n有理有据地分析", "引用真实发言当庭对决"),
                ("选择聊天截图\n就能分析", "截图在设备上识别，不会发送图片"),
                ("听听朋友\n怎么说", "发送链接，无需安装应用即可投票"),
                ("暧昧的进展\n一目了然", "加入新的聊天，再测一次"),
                ("每天免费\n恋爱测试1次", "完整的判决和理由都能看")],
    "zh-Hant": [("一句「好喔！」\n有戲還是沒戲？", "AI從聊天中判斷好感度"),
                ("辯護方 vs 檢方\n有憑有據地分析", "引用真實發言當庭對決"),
                ("選擇聊天截圖\n就能分析", "截圖在裝置上辨識，不會傳送圖片"),
                ("聽聽朋友\n怎麼說", "傳送連結，不用安裝App就能投票"),
                ("曖昧的進展\n一目瞭然", "加入新的聊天，再測一次"),
                ("每天免費\n戀愛測驗1次", "完整的判決和理由都看得到")],
    "ko": [("“ㅋㅋ 그래!”\n썸일까, 예의일까?", "대화를 보고 AI가 호감도를 판정"),
           ("변호인 vs 검사\n근거로 따져요", "실제 메시지를 인용해 맞대결"),
           ("대화 캡처만\n고르면 끝", "이미지는 기기 안에서 읽고 보내지 않아요"),
           ("친구들 생각도\n들어 봐요", "링크만 보내면 앱 없이 투표"),
           ("썸의 변화가\n그래프로 보여요", "새 대화를 더해 다시 한번"),
           ("매일 1회 무료\n호감도 테스트", "판결과 이유를 모두 볼 수 있어요")],
    "es": [("«jaja, sí»\n¿Le gusto o no?", "La IA mide el interés en tu chat"),
           ("Dos abogados IA\ndebaten tu chat", "Siempre citan mensajes reales"),
           ("Solo elige una\ncaptura del chat", "Se lee en tu dispositivo, no se envía"),
           ("Que voten\ntus amigos", "Envía un enlace. Sin instalar la app"),
           ("Mira cómo\ncambia el interés", "Añade mensajes y reabre el caso"),
           ("Un juicio gratis\ncada día", "Con veredicto completo y motivos")],
    "pt-BR": [("“haha, bora!”\nGosta de mim?", "A IA mede o interesse na conversa"),
              ("Dois advogados IA\ndebatem o crush", "Sempre citam mensagens reais"),
              ("É só escolher\num print", "Lido no seu aparelho, nunca enviado"),
              ("Deixe os amigos\nvotarem", "Envie um link. Sem instalar o app"),
              ("Veja o interesse\nmudar", "Adicione mensagens e reabra o caso"),
              ("Um julgamento\ngrátis por dia", "Com veredicto completo e motivos")],
}
FONTS = {
    "ko": '"Apple SD Gothic Neo",sans-serif',
    "es": '"SF Pro Rounded","SF Pro Display",-apple-system,"Helvetica Neue",sans-serif',
    "pt-BR": '"SF Pro Rounded","SF Pro Display",-apple-system,"Helvetica Neue",sans-serif',
    "ja": '"Hiragino Sans","Hiragino Kaku Gothic ProN",sans-serif',
    "en": '"SF Pro Rounded","SF Pro Display",-apple-system,"Helvetica Neue",sans-serif',
    "zh-Hans": '"PingFang SC",sans-serif',
    "zh-Hant": '"PingFang TC",sans-serif',
}

PAGE = """<!doctype html><html lang="{lang}"><meta charset="utf-8"><style>
html,body{{margin:0;width:{w}px;height:{h}px;overflow:hidden}}
body{{background:radial-gradient(900px 700px at 85% 4%,#FFC4D2 0%,rgba(255,196,210,0) 70%),linear-gradient(#FFDDE2,#FFF4EA);
  font-family:{font};display:flex;flex-direction:column;align-items:center}}
h1{{margin:0;padding:120px 40px 0;text-align:center;white-space:pre;font-size:{size}px;line-height:1.22;font-weight:900;color:#5A3038}}
p{{margin:26px 0 62px;padding:18px 44px;border-radius:99px;background:#C9305F;color:#fff;font-size:{sub}px;line-height:1.3;font-weight:700;white-space:nowrap}}
img{{width:1130px;flex:none;border:15px solid #1D1420;border-radius:130px;box-shadow:0 40px 90px rgba(140,60,80,.28);display:block}}
</style><h1>{headline}</h1><p>{note}</p><img src="{src}"></html>"""

def main():
    work = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path(tempfile.mkdtemp())
    work.mkdir(parents=True, exist_ok=True)
    only = sys.argv[2:]  # 言語を並べると、その言語だけ作る
    for lang, lines in HEADLINES.items():
        if only and lang not in only:
            continue
        out_dir = ROOT / "screenshots" / lang
        out_dir.mkdir(parents=True, exist_ok=True)
        for i, (slide, (headline, note)) in enumerate(zip(SLIDES, lines), start=1):
            raw = work / f"{lang}-{slide}-raw.png"
            raw.write_bytes((ROOT / "screenshots-raw" / lang / f"{slide}.png").read_bytes())
            page = work / f"{lang}-{slide}.html"
            page.write_text(PAGE.format(lang=lang, w=W, h=H, font=FONTS[lang], headline=html.escape(headline), note=html.escape(note),
                                        size={"en": 142, "es": 134, "pt-BR": 134}.get(lang, 136), sub=48, src=raw.name), encoding="utf-8")
            shot = work / f"{lang}-{slide}.png"
            shot.unlink(missing_ok=True)
            # Chrome は画像を書き出した後に異常終了することがあるので、終了コードではなく画像で確かめる
            subprocess.run([CHROME, "--headless=new", "--hide-scrollbars", "--force-device-scale-factor=1",
                            f"--window-size={W},{H}", f"--screenshot={shot}", page.as_uri()],
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            # App Store はアルファ付き画像を受け付けないので RGB で保存
            image = Image.open(shot).convert("RGB")
            assert image.size == (W, H), image.size
            image.save(out_dir / f"{i:02d}_{slide}.png")
            # 6.3インチ用（1206x2622）。縦横比がほぼ同じなので縮小するだけ
            small_dir = ROOT / "screenshots-6.3" / lang
            small_dir.mkdir(parents=True, exist_ok=True)
            image.resize(SMALL, Image.LANCZOS).save(small_dir / f"{i:02d}_{slide}.png")
            print(out_dir.name, f"{i:02d}_{slide}.png")

if __name__ == "__main__":
    main()
