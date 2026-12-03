#!/usr/bin/env python3
"""生成学习卡片 App 的启动图标（极简描边版）。

设计：纯白背景 + 单一蓝色的描边卡片，卡片内文字线条同为蓝色；
无渐变、无阴影、无星标、无填充色块。描边宽度与线条粗细接近，
整体呈单线风格，缩小到 48px 仍能认清「一张卡片」。

输出到 assets/icon/：
  app_icon.png             1024x1024 满版图标（旧版 Android / 通用）
  app_icon_background.png  1024x1024 自适应图标背景层（纯白）
  app_icon_foreground.png  1024x1024 自适应图标前景层（透明底，内容居中留白）

依赖：pip install pillow
用法：python3 tools/generate_app_icon.py
"""

from __future__ import annotations

import os

from PIL import Image, ImageDraw

BASE = 1024
S = 4  # 超采样倍率，保证边缘锐利
W = BASE * S

BLUE = (37, 99, 235)   # #2563EB，唯一使用的颜色
WHITE = (255, 255, 255)

OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "icon")


def draw_card(
    canvas: Image.Image,
    width: float,
    height: float,
    center: tuple[float, float] | None = None,
) -> None:
    """在画布上画一张白底蓝色描边卡片，内部蓝色线条表示文字。"""
    cx, cy = center if center else (canvas.width / 2, canvas.height / 2)
    left, top = cx - width / 2, cy - height / 2
    right, bottom = cx + width / 2, cy + height / 2
    radius = width * 0.100

    draw = ImageDraw.Draw(canvas)

    # 卡片描边：宽度按画布尺寸取，保证整个图标里线宽一致
    stroke = int(canvas.width * 0.028)
    draw.rounded_rectangle(
        (left, top, right, bottom),
        radius=radius,
        fill=WHITE + (255,),
        outline=BLUE + (255,),
        width=stroke,
    )

    # 内容行：与描边同色同粗，起点让开描边宽度
    pad = width * 0.150 + stroke / 2
    inner_left = left + pad
    content_w = (right - pad) - inner_left

    title_h = height * 0.072
    line_h = height * 0.043
    gap = height * 0.066
    rows = [
        (0.62, title_h),
        (1.00, line_h),
        (0.84, line_h),
        (0.54, line_h),
    ]

    total_h = sum(row[1] for row in rows) + gap * (len(rows) - 1)
    y = top + (height - total_h) / 2

    for ratio, height_ in rows:
        draw.rounded_rectangle(
            (inner_left, y, inner_left + content_w * ratio, y + height_),
            radius=height_ / 2,
            fill=BLUE + (255,),
        )
        y += height_ + gap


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
    # 1. 满版图标：白底 + 居中描边卡片
    icon = Image.new("RGBA", (W, W), WHITE + (255,))
    draw_card(icon, W * 0.505, W * 0.660)
    save(icon, "app_icon.png", rgb=True)

    # 2. 自适应背景层：纯白
    save(Image.new("RGBA", (W, W), WHITE + (255,)), "app_icon_background.png", rgb=True)

    # 3. 自适应前景层：透明底，卡片收在中心 ~60% 安全区
    foreground = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    draw_card(foreground, W * 0.345, W * 0.450)
    save(foreground, "app_icon_foreground.png", rgb=False)


if __name__ == "__main__":
    main()
