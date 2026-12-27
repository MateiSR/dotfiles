#!/usr/bin/env python3
"""Render the black wallpapers in .config/dotfiles/wallpapers.

    python extras/wallpapers/generate.py [name ...]

Needs numpy, scipy and Pillow. Every image is computed in linear light, with
lengths in units of the image height, so a drawing does not depend on the size.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates

OUTPUT = Path(__file__).resolve().parents[2] / ".config/dotfiles/wallpapers"
WIDTH, HEIGHT = 3840, 2160
SUPERSAMPLE = 2
ASPECT = WIDTH / HEIGHT


def screen():
    """Sample positions: x as a row, y (downwards) as a column."""
    rows, columns = HEIGHT * SUPERSAMPLE, WIDTH * SUPERSAMPLE
    x = (np.arange(columns, dtype=np.float32) + 0.5) / rows
    y = (np.arange(rows, dtype=np.float32) + 0.5) / rows
    return x[None, :], y[:, None]


def coverage(distance):
    """Antialiased mask of a shape, given the distance inside its edge."""
    return np.clip(distance * HEIGHT * SUPERSAMPLE + 0.5, 0, 1)


def smoothstep(low, high, value):
    t = np.clip((value - low) / (high - low), 0, 1)
    return t * t * (3 - 2 * t)


def linear(hex_color):
    srgb = np.array([int(hex_color[i : i + 2], 16) for i in (1, 3, 5)]) / 255
    return np.where(srgb <= 0.04045, srgb / 12.92, ((srgb + 0.055) / 1.055) ** 2.4).astype(np.float32)


def sample(tile, x, y, order=1):
    """Read a tile that repeats in both directions."""
    height, width = tile.shape
    position = np.broadcast_arrays(y % height, x % width)
    return map_coordinates(tile, position, order=order, mode="grid-wrap", output=np.float32)


def noise(x, y, seed):
    """Smooth noise with unit variance and features about two units wide."""
    lattice = np.random.default_rng(seed).standard_normal((256, 256))
    lattice = gaussian_filter(lattice, 0.72, mode="wrap")
    return sample((lattice / lattice.std()).astype(np.float32), x, y, order=3)


def skyline(x, seed, scale):
    """Outline of a mountain range, 0 to 1: the highest of four ridges at each x."""
    ridge = 17.5 * np.arange(4, dtype=np.float32)[:, None]
    height = sum(0.47**i * -np.abs(noise(x * scale * 2**i, ridge, seed + i)) for i in range(11)).max(axis=0)
    return (height - height.min()) / np.ptp(height)


def red_sun_ridge():
    x, y = screen()
    sun = coverage(0.17 - np.hypot(x - 0.59 * ASPECT, y - 0.74))
    ridge = coverage(0.60 + 0.22 * (1 - skyline(x, 250, 1.0)) - y)
    mist = 0.05 * smoothstep(0.56, 0.80, y)
    return (sun[..., None] * linear("#D43D55") + mist[..., None]) * ridge[..., None]


def moonlit_sea():
    """Glitter path of a moon above the frame: brightness follows how likely a wave slope mirrors it."""
    horizon, eye_height, focal, moon = 0.40, 3.2, 1.4, np.radians(22)
    x, y = screen()
    sky_rows = int((y <= horizon).sum())
    below = y[sky_rows:] - horizon
    distance = eye_height * focal / below
    across = (x - 0.64 * ASPECT) * distance / focal
    pixel_length = distance / below / (HEIGHT * SUPERSAMPLE)

    # The slope that reflects the moon into the eye is given by the half vector.
    ray = np.sqrt(across**2 + distance**2 + eye_height**2)
    half = -across / ray, np.cos(moon) - distance / ray, np.sin(moon) + eye_height / ray
    facing = (half[1] * np.cos(moon) + half[2] * np.sin(moon)) / np.sqrt(sum(h * h for h in half))

    rng = np.random.default_rng(1)
    size = 1024
    ky, kx = np.fft.fftfreq(size, 1 / size)[:, None], np.fft.rfftfreq(size, 1 / size)[None, :]
    k = np.hypot(kx, ky)
    k[0, 0] = 1
    spectrum = np.exp(-((np.log2(k / 64) / 0.45) ** 2)) * (np.abs(ky) / k) ** 3

    octaves = 9
    variance = 0.03 / octaves
    miss_x, miss_y = -half[0] / half[2], -half[1] / half[2]
    unresolved = 4e-4
    for octave in range(octaves):
        wavelength = 14 * 0.62**octave
        waves = spectrum * np.fft.rfft2(rng.standard_normal((size, size)))
        slopes = [np.fft.irfft2(1j * component / k * waves).astype(np.float32) for component in (kx, ky)]
        scale = np.sqrt(variance / sum(slope.var() for slope in slopes))
        shift = rng.random(2) * size
        # Waves shorter than a pixel only widen the reflection.
        resolved = np.exp(-((1.2 * pixel_length / wavelength) ** 2))
        position = across * 64 / wavelength + shift[0], distance * 64 / wavelength + shift[1]
        miss_x = miss_x - resolved * scale * sample(slopes[0], *position)
        miss_y = miss_y - resolved * scale * sample(slopes[1], *position)
        unresolved = unresolved + (1 - resolved**2) * variance / 2

    fresnel = 0.02 + 0.98 * (1 - facing) ** 5
    light = np.exp(-(miss_x**2 + miss_y**2) / (2 * unresolved)) / unresolved
    light *= fresnel * ray / eye_height * np.exp(-0.012 / below)
    image = np.zeros((y.size, x.size), np.float32)
    image[sky_rows:] = 0.8 * (1 - np.exp(-light / 600))
    return image


def dunes():
    """Dunes in low sun from the right: gentle slopes catch the light, slip faces stay black."""
    seed, spacing, crest = 160, 10, 0.74
    horizon, eye_x, eye_height, focal = 0.36, 35, 4.5, 2.0
    sun = np.radians(8)

    def height(x, z):
        bend = 5 * noise(x * 0.035, z * 0.035, seed) + noise(x * 0.09, z * 0.09, seed + 1)
        phase = (x + bend) / spacing % 1
        lit_side = np.clip(1 - phase / crest, 0, 1) ** 2.6
        slip_face = np.clip((phase - crest) / (1 - crest), 0, 1) ** 1.4
        size = 1.7 * np.clip(1 + 0.35 * noise(x * 0.05, z * 0.05, seed + 2), 0.3, None)
        return size * (lit_side + slip_face) + 0.35 * noise(x * 0.05, z * 0.05, seed + 3)

    # Find where each ray lands: the first depth at which the terrain rises above it.
    x, y = screen()
    direction = (x[0] - ASPECT / 2) / focal
    depth = np.geomspace(6, 88, 3000, dtype=np.float32)
    terrain = height(eye_x + direction * depth[:, None], depth[:, None])
    visible = np.maximum.accumulate((terrain - eye_height) / depth[:, None] * focal)
    hit = np.stack([np.interp(horizon - y[:, 0], column, depth, right=np.inf) for column in visible.T], axis=1)
    sky = np.isinf(hit)
    z = np.where(sky, 88, hit).astype(np.float32)
    x = eye_x + direction * z

    # Sweeping towards the sun gives the height below which each point is in shadow.
    extent, columns, rows = 90, 16384, 1024
    grid_x = np.arange(columns, dtype=np.float32) * extent / columns
    grid_z = np.arange(rows, dtype=np.float32) * extent / rows
    fall = grid_x * np.tan(sun)
    shadow = np.maximum.accumulate((height(grid_x, grid_z[:, None]) - fall)[:, ::-1], axis=1)[:, ::-1] + fall
    ground = height(x, z)
    shade = sample(shadow, x * columns / extent, z * rows / extent) - ground
    in_sun = 1 - smoothstep(0, 0.05, shade)

    step = 0.01
    slope_x = (height(x + step, z) - ground) / step
    slope_z = (height(x, z + step) - ground) / step
    facing = np.sin(sun) - slope_x * np.cos(sun) * 0.98 + slope_z * np.cos(sun) * 0.2
    facing = np.clip(facing / np.sqrt(1 + slope_x**2 + slope_z**2), 0, None)
    haze = np.exp(-np.clip(z - 15, 0, None) / 45) * (1 - smoothstep(55, 85, z))
    return np.where(sky, 0, 0.9 * (facing * in_sun * haze) ** 1.7)


def star_trails():
    """An hour and a half of stars turning around the pole, cut off by a mountain range."""
    x, y = screen()
    rows, columns = y.size, x.size
    rng = np.random.default_rng(5)
    turn = np.radians(24)
    image = np.zeros(rows * columns)
    for _ in range(900):
        radius, start = 1.5 * np.sqrt(rng.random()), 2 * np.pi * rng.random()
        # Faint stars far outnumber bright ones.
        brightness = min(rng.random() ** -0.65, 12)
        angle = start + turn * np.linspace(0, 1, int(2 * turn * radius * rows) + 2)
        column = (0.64 * ASPECT + radius * np.cos(angle)) * rows
        row = (0.60 + radius * np.sin(angle)) * rows
        inside = (column >= 0) & (column < columns - 1) & (row >= 0) & (row < rows - 1)
        column, row = column[inside], row[inside]
        left, top = column.astype(int), row.astype(int)
        right_share, bottom_share = column - left, row - top
        corner = top * columns + left
        np.add.at(image, corner, brightness * (1 - right_share) * (1 - bottom_share))
        np.add.at(image, corner + 1, brightness * right_share * (1 - bottom_share))
        np.add.at(image, corner + columns, brightness * (1 - right_share) * bottom_share)
        np.add.at(image, corner + columns + 1, brightness * right_share * bottom_share)
    image = gaussian_filter(image.reshape(rows, columns), rows / 2400, truncate=3)
    return 0.06 * image * coverage(0.66 + 0.25 * (1 - skyline(x, 450, 1.0)) - y)


def crescent():
    """A planet lit from behind, with a thin blue line of air on the limb."""
    radius, towards_sun, phase = 0.40, np.radians(32), np.radians(146)
    air_depth = 0.0018
    x, y = screen()
    x, y = (x - 0.68 * ASPECT) / radius, (y - 0.55) / radius
    r = np.hypot(x, y)
    along = x * np.cos(towards_sun) - y * np.sin(towards_sun)
    disc = coverage((1 - r) * radius)
    sunlight = along * np.sin(phase) + np.sqrt(np.clip(1 - r * r, 0, None)) * np.cos(phase)
    ground = 0.55 * disc * np.clip(sunlight, 0, None)
    air = np.exp(-np.abs(r - 1) / np.where(r > 1, air_depth, 3 * air_depth))
    air = 0.35 * air * smoothstep(0, 1, along / r) ** 1.5
    return ground[..., None] * linear("#F8FBFF") + air[..., None] * linear("#6AA2E8")


def save(image, path):
    blocks = image.reshape(HEIGHT, SUPERSAMPLE, WIDTH, SUPERSAMPLE, -1)
    light = np.clip(blocks.mean(axis=(1, 3)), 0, 1)
    srgb = np.where(light <= 0.0031308, 12.92 * light, 1.055 * light ** (1 / 2.4) - 0.055)

    # Dither with blue noise in [0, 1): it breaks up banding and leaves black at exactly 0.
    white = np.random.default_rng(0).random((256, 256))
    blue = (white - gaussian_filter(white, 1.5, mode="wrap")).argsort(axis=None).argsort() / white.size
    threshold = np.tile(blue.reshape(256, 256), (HEIGHT // 256 + 1, WIDTH // 256 + 1))[:HEIGHT, :WIDTH, None]
    pixels = np.floor(srgb * 255 + threshold).astype(np.uint8)

    Image.fromarray(pixels.squeeze()).save(path, optimize=True)
    black = (pixels == 0).all(axis=2).mean()
    print(f"{path.name}: {black:.1%} black, {path.stat().st_size / 1e6:.2f} MB")


WALLPAPERS = {
    "crescent": crescent,
    "dunes": dunes,
    "moonlit-sea": moonlit_sea,
    "red-sun-ridge": red_sun_ridge,
    "star-trails": star_trails,
}

if __name__ == "__main__":
    for name in sys.argv[1:] or WALLPAPERS:
        save(WALLPAPERS[name](), OUTPUT / f"{name}.png")
