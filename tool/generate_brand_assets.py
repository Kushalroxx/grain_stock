from math import cos, radians, sin
from pathlib import Path

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]
SIZE = 1024
SCALE = 3

BACKGROUND = (28, 26, 24, 255)
SURFACE = (39, 36, 31, 255)
HAIRLINE = (58, 54, 48, 255)
AMBER = (245, 160, 12, 255)
AMBER_SHADE = (207, 123, 5, 255)
INK = (245, 243, 239, 255)


def _draw_mark() -> Image.Image:
    canvas = Image.new("RGBA", (SIZE * SCALE, SIZE * SCALE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)

    def point(x: float, y: float) -> tuple[int, int]:
        return round(x * SCALE), round(y * SCALE)

    def line(points: list[tuple[float, float]], color: tuple, width: int) -> None:
        scaled = [point(x, y) for x, y in points]
        draw.line(
            scaled,
            fill=color,
            width=width * SCALE,
            joint="curve",
        )
        radius = width * SCALE // 2
        for x, y in scaled:
            draw.ellipse((x - radius, y - radius, x + radius, y + radius), fill=color)

    def seed(
        center_x: float,
        center_y: float,
        width: float,
        height: float,
        angle: float,
    ) -> None:
        local = [
            (0, -height / 2),
            (width / 2, -height / 4),
            (width / 2, height / 5),
            (0, height / 2),
            (-width / 2, height / 5),
            (-width / 2, -height / 4),
        ]
        theta = radians(angle)

        def transformed(x: float, y: float) -> tuple[float, float]:
            return (
                center_x + x * cos(theta) - y * sin(theta),
                center_y + x * sin(theta) + y * cos(theta),
            )

        draw.polygon(
            [point(*transformed(x, y)) for x, y in local],
            fill=AMBER,
        )
        vein = [
            transformed(0, -height * 0.16),
            transformed(0, height * 0.28),
        ]
        draw.line(
            [point(*coordinate) for coordinate in vein],
            fill=AMBER_SHADE,
            width=4 * SCALE,
        )

    line(
        [(280, 735), (405, 620), (497, 680), (666, 500), (724, 441)],
        AMBER,
        32,
    )
    draw.polygon(
        [point(780, 385), point(756, 496), point(693, 441)],
        fill=AMBER,
    )

    seed(520, 327, 76, 144, 8)
    seed(466, 399, 72, 132, -44)
    seed(570, 405, 72, 132, 44)
    seed(445, 492, 72, 132, -46)
    seed(592, 499, 72, 132, 46)

    line([(493, 700), (500, 582), (516, 450), (530, 307)], INK, 18)

    return canvas.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def _fit(
    source: Image.Image,
    width: int,
    height: int,
    target_ratio: float,
) -> Image.Image:
    bbox = source.getbbox()
    if bbox is None:
        raise ValueError("Brand artwork is empty.")
    artwork = source.crop(bbox)
    target_width = width * target_ratio
    target_height = height * target_ratio
    scale = min(target_width / artwork.width, target_height / artwork.height)
    artwork = artwork.resize(
        (round(artwork.width * scale), round(artwork.height * scale)),
        Image.Resampling.LANCZOS,
    )
    canvas = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    canvas.alpha_composite(
        artwork,
        ((width - artwork.width) // 2, (height - artwork.height) // 2),
    )
    return canvas


def _icon(artwork: Image.Image, size: int) -> Image.Image:
    icon = Image.new("RGBA", (size, size), BACKGROUND)
    draw = ImageDraw.Draw(icon)
    inset = round(size * 0.075)
    draw.ellipse(
        (inset, inset, size - inset, size - inset),
        fill=SURFACE,
        outline=HAIRLINE,
        width=max(1, round(size * 0.008)),
    )
    icon.alpha_composite(_fit(artwork, size, size, 0.73))
    return icon


def _save_resized(
    source: Image.Image,
    path: Path,
    size: int,
    *,
    mode: str | None = None,
) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    resized = source.resize((size, size), Image.Resampling.LANCZOS)
    if mode is not None:
        resized = resized.convert(mode)
    resized.save(path)


def _save_brand_icons(artwork: Image.Image) -> None:
    brand = ROOT / "assets" / "brand"
    brand.mkdir(parents=True, exist_ok=True)
    icon = _icon(artwork, SIZE)
    mark = _fit(artwork, SIZE, SIZE, 0.73)
    icon.save(brand / "grain_stock_icon.png")
    mark.save(brand / "grain_stock_mark.png")

    android_densities = {
        "mdpi": 1,
        "hdpi": 1.5,
        "xhdpi": 2,
        "xxhdpi": 3,
        "xxxhdpi": 4,
    }
    android_root = ROOT / "android" / "app" / "src" / "main" / "res"
    for density, multiplier in android_densities.items():
        mipmap = android_root / f"mipmap-{density}"
        _save_resized(icon, mipmap / "ic_launcher.png", round(48 * multiplier))
        _fit(artwork, round(108 * multiplier), round(108 * multiplier), 0.58).save(
            mipmap / "ic_launcher_foreground.png"
        )
        launch_size = round(160 * multiplier)
        launch_path = android_root / f"drawable-{density}" / "launch_mark.png"
        launch_path.parent.mkdir(parents=True, exist_ok=True)
        _fit(artwork, launch_size, launch_size, 0.68).save(launch_path)

    ios_sizes = {
        "Icon-App-20x20@1x.png": 20,
        "Icon-App-20x20@2x.png": 40,
        "Icon-App-20x20@3x.png": 60,
        "Icon-App-29x29@1x.png": 29,
        "Icon-App-29x29@2x.png": 58,
        "Icon-App-29x29@3x.png": 87,
        "Icon-App-40x40@2x.png": 80,
        "Icon-App-40x40@3x.png": 120,
        "Icon-App-60x60@2x.png": 120,
        "Icon-App-60x60@3x.png": 180,
        "Icon-App-76x76@1x.png": 76,
        "Icon-App-76x76@2x.png": 152,
        "Icon-App-83.5x83.5@2x.png": 167,
        "Icon-App-1024x1024@1x.png": 1024,
    }
    ios_icons = (
        ROOT
        / "ios"
        / "Runner"
        / "Assets.xcassets"
        / "AppIcon.appiconset"
    )
    for filename, size in ios_sizes.items():
        _save_resized(icon, ios_icons / filename, size, mode="RGB")

    launch_images = (
        ROOT
        / "ios"
        / "Runner"
        / "Assets.xcassets"
        / "LaunchImage.imageset"
    )
    for scale in (1, 2, 3):
        width, height = 168 * scale, 185 * scale
        launch = Image.new("RGBA", (width, height), (0, 0, 0, 0))
        launch.alpha_composite(_fit(artwork, width, height, 0.82))
        filename = "LaunchImage.png" if scale == 1 else f"LaunchImage@{scale}x.png"
        launch.save(launch_images / filename)

    web_root = ROOT / "web"
    _save_resized(icon, web_root / "favicon.png", 64)
    web_icons = web_root / "icons"
    for name, size in (
        ("Icon-192.png", 192),
        ("Icon-512.png", 512),
        ("Icon-maskable-192.png", 192),
        ("Icon-maskable-512.png", 512),
    ):
        _save_resized(icon, web_icons / name, size)

    mac_icons = (
        ROOT
        / "macos"
        / "Runner"
        / "Assets.xcassets"
        / "AppIcon.appiconset"
    )
    for filename, size in (
        ("app_icon_16.png", 16),
        ("app_icon_32.png", 32),
        ("app_icon_64.png", 64),
        ("app_icon_128.png", 128),
        ("app_icon_256.png", 256),
        ("app_icon_512.png", 512),
        ("app_icon_1024.png", 1024),
    ):
        _save_resized(icon, mac_icons / filename, size, mode="RGB")


def main() -> None:
    _save_brand_icons(_draw_mark())


if __name__ == "__main__":
    main()
