#!/usr/bin/env python3
"""生成学习卡片 App 的启动图标。

输出到 assets/icon/：
  app_icon.png             1024x1024 满版图标（旧版 Android / 通用）
  app_icon_background.png  1024x1024 自适应图标背景层（纯渐变）
  app_icon_foreground.png  1024x1024 自适应图标前景层（透明底，内容居中留白）

依赖：pip install pillow
用法：python3 tools/generate_app_icon.py
"""

from __future__ import annotations

import math
import os

from PIL import Image, ImageDraw, ImageFilter

BASE = 1024
S = 4  # 超采样倍率，保证边缘锐利
W = BASE * S

TOP = (79, 143, 247)      # #4F8FF7
BOTTOM = (30, 64, 175)    # #1E40AF
CARD = (255, 255, 255)
STRIP = (59, 130, 246)    # #3B82F6，呼应默认皮肤顶部色条
TITLE_LINE = (30, 41, 59)
LINE = (203, 213, 225)
LINE_SOFT = (226, 232, 240)
MARK = (252, 211, 77)
STAR = (245, 158, 11)

OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "icon")


def lerp(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))  # type: ignore[return-value]


def gradient(size: int) -> Image.Image:
    """竖直渐变，按行绘制后放大。"""
    column = Image.new("RGB", (1, size))
    draw = ImageDraw.Draw(column)
    for y in range(size):
        draw.point((0, y), fill=lerp(TOP, BOTTOM, y / (size - 1)))
    return column.resize((size, size), Image.BICUBIC)


def backdrop(size: int) -> Image.Image:
    """渐变底 + 左上柔光。"""
    img = gradient(size).convert("RGBA")

    glow = Image.new("L", (size, size), 0)
    ImageDraw.Draw(glow).ellipse(
        (-int(size * 0.35), -int(size * 0.40), int(size * 0.85), int(size * 0.80)),
        fill=80,
    )
    glow = glow.filter(ImageFilter.GaussianBlur(size // 7))
    light = Image.new("RGBA", (size, size), (255, 255, 255, 0))
    light.putalpha(glow)
    return Image.alpha_composite(img, light)


def star_points(cx: float, cy: float, outer: float, inner: float) -> list[tuple[float, float]]:
    points = []
    for i in range(10):
        radius = outer if i % 2 == 0 else inner
        angle = -math.pi / 2 + i * math.pi / 5
        points.append((cx + radius * math.cos(angle), cy + radius * math.sin(angle)))
    return points


def draw_card(
    canvas: Image.Image,
    center: tuple[float, float],
    width: float,
    height: float,
    radius: float,
    with_shadow: bool = True,
) -> None:
    """在画布上画一张白色卡片：阴影 + 圆角卡面 + 顶部色条 + 文字线条 + 星标。"""
    cx, cy = center
    left, top = cx - width / 2, cy - height / 2
    right, bottom = cx + width / 2, cy + height / 2

    if with_shadow:
        shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
        ImageDraw.Draw(shadow).rounded_rectangle(
            (left, top + height * 0.035, right, bottom + height * 0.035),
            radius=radius,
            fill=(15, 23, 42, 110),
        )
        shadow = shadow.filter(ImageFilter.GaussianBlur(width * 0.075))
        canvas.alpha_composite(shadow)

    draw = ImageDraw.Draw(canvas)
    draw.rounded_rectangle((left, top, right, bottom), radius=radius, fill=CARD)

    # 顶部色条，用卡片圆角遮罩裁出上边缘弧度
    strip_h = height * 0.075
    strip = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(strip).rectangle((left, top, right, top + strip_h), fill=STRIP + (255,))
    mask = Image.new("L", canvas.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((left, top, right, bottom), radius=radius, fill=255)
    strip.putalpha(Image.composite(strip.getchannel("A"), Image.new("L", canvas.size, 0), mask))
    canvas.alpha_composite(strip)

    # 内容行：标题 + 4 条正文 + 1 条高亮，整体在色条以下垂直居中
    inner_left = left + width * 0.10
    inner_right = right - width * 0.10
    content_w = inner_right - inner_left

    title_h = height * 0.078
    line_h = height * 0.044
    gap = height * 0.056
    rows = [
        (0.64, title_h, TITLE_LINE),
        (0.98, line_h, LINE),
        (0.86, line_h, LINE),
        (0.94, line_h, LINE_SOFT),
        (0.74, line_h, LINE_SOFT),
        (0.46, line_h, MARK),
    ]

    total_h = sum(row[1] for row in rows) + gap * (len(rows) - 1)
    available_top = top + strip_h
    y = available_top + ((bottom - available_top) - total_h) / 2

    for width_ratio, height_, color in rows:
        draw.rounded_rectangle(
            (inner_left, y, inner_left + content_w * width_ratio, y + height_),
            radius=height_ / 2,
            fill=color,
        )
        y += height_ + gap

    # 右上角星标
    star_r = width * 0.16
    draw.polygon(
        star_points(right - star_r * 0.55, top + star_r * 0.62, star_r, star_r * 0.45),
        fill=STAR,
    )


def save(img: Image.Image, name: str, *, rgb: bool) -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    final = img.resize((BASE, BASE), Image.LANCZOS)
    path = os.path.join(OUT_DIR, name)
    if rgb:
        final.convert("RGB").save(path, optimize=True)
    else:
        final.save(path, optimize=True)
    print(f"wrote {path} ({os.path.getsize(path) // 1024} KB)")


def main() -> None:
    # 1. 满版图标
    icon = backdrop(W)
    draw_card(icon, (W / 2, W / 2 + W * 0.010), W * 0.50, W * 0.60, W * 0.055)
    save(icon, "app_icon.png", rgb=True)

    # 2. 自适应背景层：纯渐变，不带卡片
    save(backdrop(W), "app_icon_background.png", rgb=True)

    # 3. 自适应前景层：透明底，内容收在中心 ~60% 安全区
    foreground = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    draw_card(foreground, (W / 2, W / 2), W * 0.36, W * 0.43, W * 0.040)
    save(foreground, "app_icon_foreground.png", rgb=False)


if __name__ == "__main__":
    main()
