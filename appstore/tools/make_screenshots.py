#!/usr/bin/env python3
"""App Store 用スクリーンショット（6.9インチ 1320x2868 と 6.3インチ 1206x2622）を生成する。

  python3 appstore/tools/make_screenshots.py [作業用ディレクトリ]

screenshots-raw/<言語>/<画面>.png（シミュレータの素の画面）に見出しと端末枠を付けて
screenshots/<言語>/ と screenshots-6.3/<言語>/ に書き出す。Google Chrome と Pillow が必要。
"""
import html, pathlib, subprocess, sys, tempfile
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[1]
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
W, H = 1320, 2868
SMALL = (1206, 2622)

# 掲載順: 審理 → 判決 → 証拠の提出 → 事件簿 → ホーム
SLIDES = ["trial", "verdict", "evidence", "cases", "home"]
HEADLINES = {
    "ja":      ["弁護側 vs 検察側。\nAIが恋を審理", "根拠つきで\n「脈あり度」を判決", "トークのスクショを\n証拠に出すだけ", "新しいトークで再審。\n脈の変化が見える", "毎日1回、\n無料で開廷"],
    "en":      ["Two AI lawyers\nargue your crush", "A verdict\nwith real evidence", "Just submit\na chat screenshot", "Reopen the case,\nsee signals change", "One free trial\nevery day"],
    "zh-Hans": ["辩护方 vs 控方\nAI审理你的恋情", "有理有据\n判决好感度", "提交聊天截图\n作为证据", "加入新聊天重审\n看见变化", "每天免费\n开庭1次"],
    "zh-Hant": ["辯護方 vs 檢方\nAI審理你的戀情", "有憑有據\n判決好感度", "提交聊天截圖\n作為證據", "加入新聊天重審\n看見變化", "每天免費\n開庭1次"],
}
FONTS = {
    "ja": '"Hiragino Sans","Hiragino Kaku Gothic ProN",sans-serif',
    "en": '"SF Pro Rounded","SF Pro Display",-apple-system,"Helvetica Neue",sans-serif',
    "zh-Hans": '"PingFang SC",sans-serif',
    "zh-Hant": '"PingFang TC",sans-serif',
}

PAGE = """<!doctype html><html lang="{lang}"><meta charset="utf-8"><style>
html,body{{margin:0;width:{w}px;height:{h}px;overflow:hidden}}
body{{background:radial-gradient(900px 700px at 85% 4%,#FFC4D2 0%,rgba(255,196,210,0) 70%),linear-gradient(#FFDDE2,#FFF4EA);
  font-family:{font};display:flex;flex-direction:column;align-items:center}}
h1{{margin:0;height:590px;box-sizing:border-box;padding:150px 70px 0;display:flex;align-items:center;justify-content:center;
  text-align:center;white-space:pre-line;font-size:{size}px;line-height:1.28;font-weight:800;color:#5A3038;letter-spacing:.01em}}
img{{width:1010px;border:14px solid #1D1420;border-radius:118px;box-shadow:0 40px 90px rgba(140,60,80,.28);display:block}}
</style><h1>{headline}</h1><img src="{src}"></html>"""

def main():
    work = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path(tempfile.mkdtemp())
    work.mkdir(parents=True, exist_ok=True)
    for lang, lines in HEADLINES.items():
        out_dir = ROOT / "screenshots" / lang
        out_dir.mkdir(parents=True, exist_ok=True)
        for i, (slide, headline) in enumerate(zip(SLIDES, lines), start=1):
            raw = work / f"{lang}-{slide}-raw.png"
            raw.write_bytes((ROOT / "screenshots-raw" / lang / f"{slide}.png").read_bytes())
            page = work / f"{lang}-{slide}.html"
            page.write_text(PAGE.format(lang=lang, w=W, h=H, font=FONTS[lang], headline=html.escape(headline),
                                        size=92 if lang == "en" else 104, src=raw.name), encoding="utf-8")
            shot = work / f"{lang}-{slide}.png"
            subprocess.run([CHROME, "--headless=new", "--hide-scrollbars", "--force-device-scale-factor=1",
                            f"--window-size={W},{H}", f"--screenshot={shot}", page.as_uri()],
                           check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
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
