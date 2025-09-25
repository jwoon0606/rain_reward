#!/usr/bin/env python3
import os
from PIL import Image, ImageDraw

def create_app_icon():
    # 512x512 크기의 이미지 생성
    size = 512
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    center = size // 2

    # 배경 플랫폼 (갈색)
    platform_width = size - 60
    platform_height = size // 8
    platform_y = size - platform_height - 20
    draw.rectangle([
        (size - platform_width) // 2,
        platform_y,
        (size - platform_width) // 2 + platform_width,
        platform_y + platform_height
    ], fill=(180, 165, 116, 255))  # 갈색 플랫폼

    # 하수구 격자 (중앙)
    grate_width = size // 3
    grate_height = size // 4
    grate_x = center - grate_width // 2
    grate_y = platform_y - grate_height + 20

    # 격자 배경
    draw.rectangle([grate_x, grate_y, grate_x + grate_width, grate_y + grate_height],
                  fill=(93, 78, 55, 255))  # 어두운 갈색

    # 격자 선들
    for i in range(1, 6):
        x = grate_x + (grate_width // 6) * i
        draw.line([(x, grate_y + 10), (x, grate_y + grate_height - 10)],
                 fill=(62, 39, 35, 255), width=3)

    for i in range(1, 4):
        y = grate_y + (grate_height // 4) * i
        draw.line([(grate_x + 10, y), (grate_x + grate_width - 10, y)],
                 fill=(62, 39, 35, 255), width=3)

    # 물 웅덩이 효과
    water_width = platform_width - 100
    water_height = 30
    draw.ellipse([
        center - water_width // 2,
        platform_y - 10,
        center + water_width // 2,
        platform_y - 10 + water_height
    ], fill=(66, 165, 245, 120))  # 반투명 파란색

    # 세 개의 귀여운 캐릭터들
    char_size = size // 8
    char_y = platform_y - char_size

    # 왼쪽 녹색 캐릭터
    left_x = center - grate_width // 2 - char_size
    draw_character(draw, left_x, char_y, char_size, (129, 199, 132, 255))  # 녹색

    # 가운데 파란색 캐릭터 (우산)
    center_x = center - char_size // 2
    draw_character_with_umbrella(draw, center_x, char_y - 10, char_size, (66, 165, 245, 255))  # 파란색

    # 오른쪽 주황색 캐릭터
    right_x = center + grate_width // 2
    draw_character(draw, right_x, char_y, char_size, (255, 183, 77, 255))  # 주황색

    # 빗방울들
    for i in range(8):
        x = 80 + i * 50
        y = 50 + (i * 30) % 100
        draw.ellipse([x, y, x + 6, y + 12], fill=(129, 199, 132, 150))  # 연한 녹색 빗방울

    return img

def draw_character(draw, x, y, size, color):
    """귀여운 캐릭터 그리기 (잎사귀 버전)"""
    # 몸체
    draw.ellipse([x, y, x + size, y + size], fill=color)

    # 3D 하이라이트
    highlight_size = size // 4
    draw.ellipse([x + size // 8, y + size // 8, x + size // 8 + highlight_size, y + size // 8 + highlight_size // 2],
                fill=(255, 255, 255, 150))

    # 눈
    eye_size = size // 12
    eye_y = y + size // 3

    # 왼쪽 눈
    draw.ellipse([x + size // 4, eye_y, x + size // 4 + eye_size, eye_y + eye_size], fill=(255, 255, 255, 255))
    draw.ellipse([x + size // 4 + 2, eye_y + 2, x + size // 4 + eye_size - 2, eye_y + eye_size - 2], fill=(0, 0, 0, 255))

    # 오른쪽 눈
    draw.ellipse([x + 3 * size // 4 - eye_size, eye_y, x + 3 * size // 4, eye_y + eye_size], fill=(255, 255, 255, 255))
    draw.ellipse([x + 3 * size // 4 - eye_size + 2, eye_y + 2, x + 3 * size // 4 - 2, eye_y + eye_size - 2], fill=(0, 0, 0, 255))

    # 잎사귀 (간단한 타원으로)
    leaf_width = size // 2
    leaf_height = size // 3
    leaf_x = x + size // 4
    leaf_y = y - leaf_height // 2
    draw.ellipse([leaf_x, leaf_y, leaf_x + leaf_width, leaf_y + leaf_height], fill=(139, 195, 74, 255))

def draw_character_with_umbrella(draw, x, y, size, color):
    """우산을 든 캐릭터 그리기"""
    # 몸체
    draw.ellipse([x, y, x + size, y + size], fill=color)

    # 3D 하이라이트
    highlight_size = size // 4
    draw.ellipse([x + size // 8, y + size // 8, x + size // 8 + highlight_size, y + size // 8 + highlight_size // 2],
                fill=(255, 255, 255, 150))

    # 눈
    eye_size = size // 12
    eye_y = y + size // 3

    # 왼쪽 눈
    draw.ellipse([x + size // 4, eye_y, x + size // 4 + eye_size, eye_y + eye_size], fill=(255, 255, 255, 255))
    draw.ellipse([x + size // 4 + 2, eye_y + 2, x + size // 4 + eye_size - 2, eye_y + eye_size - 2], fill=(0, 0, 0, 255))

    # 오른쪽 눈
    draw.ellipse([x + 3 * size // 4 - eye_size, eye_y, x + 3 * size // 4, eye_y + eye_size], fill=(255, 255, 255, 255))
    draw.ellipse([x + 3 * size // 4 - eye_size + 2, eye_y + 2, x + 3 * size // 4 - 2, eye_y + eye_size - 2], fill=(0, 0, 0, 255))

    # 우산
    umbrella_width = size * 0.8
    umbrella_height = size // 3
    umbrella_x = x + size // 10
    umbrella_y = y - umbrella_height // 2

    # 우산 몸체 (반원)
    draw.pieslice([umbrella_x, umbrella_y, umbrella_x + umbrella_width, umbrella_y + umbrella_height],
                 start=0, end=180, fill=(79, 195, 247, 255))  # 하늘색

    # 우산 손잡이
    handle_x = x + size // 2
    handle_y = y - 5
    draw.line([(handle_x, handle_y), (handle_x, handle_y + size // 4)], fill=(141, 110, 99, 255), width=3)

def main():
    print("🎨 Creating Drain Reward app icon...")

    # 아이콘 생성
    icon = create_app_icon()

    # assets/icon 폴더 생성
    os.makedirs("assets/icon", exist_ok=True)

    # 다양한 사이즈로 저장
    sizes = [512, 192, 144, 96, 72, 48]

    for size in sizes:
        resized = icon.resize((size, size), Image.Resampling.LANCZOS)
        resized.save(f"assets/icon/icon_{size}.png")
        print(f"✅ Generated icon_{size}.png")

    # 메인 앱 아이콘
    icon.save("assets/icon/app_icon.png")
    print("✅ Generated app_icon.png")

    # 포어그라운드 아이콘 (안드로이드 적응형)
    icon.save("assets/icon/app_icon_foreground.png")
    print("✅ Generated app_icon_foreground.png")

    print("🎉 All icons created successfully!")
    print("📍 Icons saved in: assets/icon/")
    print("🚀 Run: flutter pub run flutter_launcher_icons:main")

if __name__ == "__main__":
    main()