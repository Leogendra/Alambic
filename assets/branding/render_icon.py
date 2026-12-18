import shutil
import xml.etree.ElementTree as ET
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
from datetime import datetime

BRANDING = Path(__file__).resolve().parent
SVG = BRANDING / "icon.svg"
RES = BRANDING.parents[1] / "android" / "app" / "src" / "main" / "res"
FONTS = BRANDING.parents[1] / "assets" / "fonts"
SHOTS = BRANDING.parents[1] / "build" / "shots_x3"
STORE = BRANDING / "store"
WEBSITE = BRANDING.parents[1] / "website" / "assets"
DENSITIES = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
SUPERSAMPLING = 8
STORE_SUPERSAMPLING = 4
SCREENSHOTS = [
    ("onboarding_permissions", "Review straight from the notification"),
    ("session_back", "Reveal, then answer in one tap"),
    ("onboarding_distillation", "Distill what you learn, one drop at a time"),
    ("group_detail", "Organize your cards in groups"),
    ("home_light", "See what is coming up"),
    ("settings_notifications", "Choose when your cards arrive"),
]
WEBSITE_SCREENSHOTS = [
    "session_back",
    "home_light",
    "group_detail",
    "distill_activate",
    "review_schedule_editor",
    "settings_notifications",
]
# Sharp in a 260 px wide frame on a 3x screen.
WEBSITE_SHOT_WIDTH = 780
TIMESTAMP = datetime.now().isoformat(sep=" ", timespec="seconds")
HEADER = f'<?xml version="1.0" encoding="utf-8"?>\n<!-- Generated from assets/branding/icon.svg at {TIMESTAMP}. -->\n'


def shapes(element, fill=None, opacity=1.0):
    # Flattens the <g>s: yields (tag, element, fill, opacity) with the group attributes applied.
    fill = element.get("fill", fill)
    opacity *= float(element.get("opacity", "1"))
    tag = element.tag.split("}")[-1]
    if tag in ("svg", "g"):
        for child in element:
            yield from shapes(child, fill, opacity)
    elif tag in ("rect", "circle"):
        yield tag, element, fill.upper(), opacity
    else:
        raise ValueError(f"Unsupported SVG element: {tag}")


def rgba(fill, opacity):
    return tuple(int(fill[i:i + 2], 16) for i in (1, 3, 5)) + (round(opacity * 255),)


def render(root, size):
    big = size * SUPERSAMPLING
    scale = big / float(root.get("viewBox").split()[2])
    image = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    for tag, element, fill, opacity in shapes(root):
        layer = Image.new("RGBA", (big, big), (0, 0, 0, 0))
        draw = ImageDraw.Draw(layer)
        if tag == "rect":
            radius = float(element.get("rx", "0")) * scale
            draw.rounded_rectangle([0, 0, big - 1, big - 1], radius=radius, fill=rgba(fill, opacity))
        else:
            cx, cy, r = (float(element.get(a)) * scale for a in ("cx", "cy", "r"))
            draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=rgba(fill, opacity))
        image = Image.alpha_composite(image, layer)
    return image.resize((size, size), Image.LANCZOS)


def vector(circles, size_dp, viewport, translate, color=None):
    # An Android vector drawable of the circles, all painted in color if given.
    paths = ""
    for cx, cy, r, fill, opacity in circles:
        alpha = "" if opacity == 1 else f' android:fillAlpha="{opacity:g}"'
        paths += (
            f'        <path android:fillColor="{color or fill}"{alpha}\n'
            f'            android:pathData="M{cx - r:g},{cy:g}a{r:g},{r:g} 0,1 0,{2 * r:g} 0a{r:g},{r:g} 0,1 0,{-2 * r:g} 0Z"/>\n'
        )
    return (
        HEADER
        + '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
        + f'    android:width="{size_dp}dp" android:height="{size_dp}dp"\n'
        + f'    android:viewportWidth="{viewport:g}" android:viewportHeight="{viewport:g}">\n'
        + f'    <group android:translateX="{translate[0]:g}" android:translateY="{translate[1]:g}">\n'
        + paths
        + "    </group>\n</vector>\n"
    )


def write(path, content):
    path.write_text(content, encoding="utf-8", newline="\n")
    print(f"Wrote {path.relative_to(BRANDING.parents[1])}")


def font(weight, size):
    return ImageFont.truetype(str(FONTS / f"DMSans-{weight}.ttf"), size)


def draw_dots(image, circles, origin, scale):
    for cx, cy, r, fill, opacity in circles:
        layer = Image.new("RGBA", image.size, (0, 0, 0, 0))
        x, y, rr = origin[0] + cx * scale, origin[1] + cy * scale, r * scale
        ImageDraw.Draw(layer).ellipse((x - rr, y - rr, x + rr, y + rr), fill=rgba(fill, opacity))
        image.alpha_composite(layer)


def store_icon(background, circles, canvas):
    # Full square: Google Play applies its own rounded mask.
    size = 512
    big = size * STORE_SUPERSAMPLING
    image = Image.new("RGBA", (big, big), background)
    draw_dots(image, circles, (0, 0), big / canvas)
    return image.resize((size, size), Image.LANCZOS).convert("RGB")


def feature_graphic(background, circles, canvas):
    w, h = 1024, 500
    big = Image.new("RGBA", (w * STORE_SUPERSAMPLING, h * STORE_SUPERSAMPLING), background)
    scale = 3.6 * STORE_SUPERSAMPLING
    draw_dots(big, circles, (40 * STORE_SUPERSAMPLING, (h * STORE_SUPERSAMPLING - canvas * scale) / 2), scale)
    image = big.resize((w, h), Image.LANCZOS)
    draw = ImageDraw.Draw(image)
    x = 430
    draw.text((x, 115), "Alambic", font=font("Bold", 120), fill="white")
    draw.text((x, 262), "Spaced repetition,\nright from the notification.",
              font=font("Medium", 40), fill=(255, 255, 255, 220), spacing=10)
    return image.convert("RGB")


def rounded(image, radius):
    mask = Image.new("L", image.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, *image.size), radius, fill=255)
    image = image.convert("RGBA")
    image.putalpha(mask)
    return image


def wrap(text, fnt, width):
    lines, line = [], ""
    for word in text.split():
        trial = f"{line} {word}".strip()
        if fnt.getlength(trial) <= width or not line:
            line = trial
        else:
            lines.append(line)
            line = word
    return lines + [line]


def store_screenshot(background, name, title):
    # 1080 x 1920 (9:16): title on top, the whole screen below.
    w, h = 1080, 1920
    canvas = Image.new("RGBA", (w, h), background)
    draw = ImageDraw.Draw(canvas)
    fnt = font("Bold", 76)
    y = 90
    for line in wrap(title, fnt, w - 160):
        draw.text((w / 2, y), line, font=fnt, fill="white", anchor="mt")
        y += 94
    top = 330
    shot = Image.open(SHOTS / f"{name}.png").convert("RGB")
    height = h - top - 70
    shot = shot.resize((round(shot.width * height / shot.height), height), Image.LANCZOS)
    canvas.alpha_composite(rounded(shot, 56), ((w - shot.width) // 2, top))
    return canvas.convert("RGB")


def save(image, path, **options):
    image.save(path, **options)
    print(f"Wrote {path.relative_to(BRANDING.parents[1])}")


def copy(source, path):
    shutil.copyfile(source, path)
    print(f"Wrote {path.relative_to(BRANDING.parents[1])}")


def store_assets(background, circles, canvas):
    # The background is the accent of icon.svg. The screenshots need the x3 captures:
    # flutter test --dart-define=shots=true --dart-define=shotScale=3 test/app test/features
    STORE.mkdir(exist_ok=True)
    save(store_icon(background, circles, canvas), STORE / "icon_512.png")
    save(feature_graphic(background, circles, canvas), STORE / "feature_graphic_1024x500.png")
    if not SHOTS.is_dir():
        print(f"Skipped the Play Store screenshots: {SHOTS.relative_to(BRANDING.parents[1])} is missing")
        return
    for index, (name, title) in enumerate(SCREENSHOTS, 1):
        save(store_screenshot(background, name, title), STORE / f"phone_{index}_{name}.png")


def website_assets():
    # The files of the landing page in website/, after the store images it reuses. The
    # Google Play badge is Google's own image, copied by hand.
    (WEBSITE / "shots").mkdir(parents=True, exist_ok=True)
    (WEBSITE / "fonts").mkdir(exist_ok=True)
    copy(SVG, WEBSITE / "icon.svg")
    copy(STORE / "icon_512.png", WEBSITE / "icon-512.png")
    copy(STORE / "feature_graphic_1024x500.png", WEBSITE / "og.png")
    for name in ["DMSans-Regular.ttf", "DMSans-Medium.ttf", "DMSans-SemiBold.ttf", "DMSans-Bold.ttf", "OFL.txt"]:
        copy(FONTS / name, WEBSITE / "fonts" / name)
    if not SHOTS.is_dir():
        print(f"Skipped the website screenshots: {SHOTS.relative_to(BRANDING.parents[1])} is missing")
        return
    for name in WEBSITE_SCREENSHOTS:
        shot = Image.open(SHOTS / f"{name}.png").convert("RGB")
        height = round(shot.height * WEBSITE_SHOT_WIDTH / shot.width)
        shot = shot.resize((WEBSITE_SHOT_WIDTH, height), Image.LANCZOS)
        save(shot, WEBSITE / "shots" / f"{name}.webp", quality=84, method=6)


if __name__ == "__main__":
    root = ET.parse(SVG).getroot()
    canvas = float(root.get("viewBox").split()[2])
    background = next(fill for tag, _, fill, _ in shapes(root) if tag == "rect")
    circles = [
        (*(float(element.get(a)) for a in ("cx", "cy", "r")), fill, opacity)
        for tag, element, fill, opacity in shapes(root) if tag == "circle"
    ]

    # Legacy launcher icons, Android 7 and older.
    for density, size in DENSITIES.items():
        path = RES / f"mipmap-{density}" / "ic_launcher.png"
        render(root, size).save(path, optimize=True)
        print(f"Wrote {path.relative_to(BRANDING.parents[1])}")

    # Adaptive icon, Android 8+: the canvas maps to the 72dp visible area of the 108dp layer.
    write(RES / "values" / "ic_launcher_background.xml",
          HEADER + f'<resources>\n    <color name="ic_launcher_background">{background}</color>\n</resources>\n')
    write(RES / "drawable" / "ic_launcher_foreground.xml",
          vector(circles, 108, canvas * 1.5, (canvas / 4, canvas / 4)))

    # Status bar icon: Android only keeps the alpha, so the circles are white, cropped to their bounds.
    left, right = min(c[0] - c[2] for c in circles), max(c[0] + c[2] for c in circles)
    top, bottom = min(c[1] - c[2] for c in circles), max(c[1] + c[2] for c in circles)
    viewport = round(max(right - left, bottom - top)) + 4
    write(RES / "drawable" / "ic_notification.xml",
          vector(circles, 24, viewport, (viewport / 2 - (left + right) / 2, viewport / 2 - (top + bottom) / 2), "#FFFFFF"))

    store_assets(rgba(background, 1), circles, canvas)
    website_assets()
