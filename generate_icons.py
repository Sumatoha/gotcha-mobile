#!/usr/bin/env python3
"""Generate minimalist Gotcha app icons for iOS App Store"""

from PIL import Image, ImageDraw, ImageFont
import os

# Colors
CREAM_BG = "#F5F0E8"  # Warm cream/beige
DARK_GRAY = "#3D3D3D"  # Dark gray for text

# iOS required icon sizes
IOS_SIZES = [
    20, 29, 40, 58, 60, 76, 80, 87, 120, 152, 167, 180, 1024
]

# Output directory
OUTPUT_DIR = "/Users/a1/Desktop/projects/gotcha-mobile/Gotcha/Gotcha/Assets.xcassets/AppIcon.appiconset"

def create_icon(size):
    """Create a single icon at the specified size"""
    # Create image with cream background
    img = Image.new('RGB', (size, size), CREAM_BG)
    draw = ImageDraw.Draw(img)

    # Calculate font size (roughly 25% of icon size for good proportions)
    font_size = int(size * 0.22)

    # Try to use a nice font, fall back to default
    font = None
    font_paths = [
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
        "/System/Library/Fonts/Helvetica.ttc",
        "/System/Library/Fonts/SFNSDisplay.ttf",
        "/Library/Fonts/Arial Bold.ttf",
    ]

    for font_path in font_paths:
        if os.path.exists(font_path):
            try:
                font = ImageFont.truetype(font_path, font_size)
                break
            except:
                continue

    if font is None:
        # Use default font (smaller)
        font = ImageFont.load_default()

    # Text to draw
    text = "Gotcha"

    # Get text bounding box for centering
    bbox = draw.textbbox((0, 0), text, font=font)
    text_width = bbox[2] - bbox[0]
    text_height = bbox[3] - bbox[1]

    # Center the text
    x = (size - text_width) // 2
    y = (size - text_height) // 2 - bbox[1]  # Adjust for font ascent

    # Draw the text
    draw.text((x, y), text, fill=DARK_GRAY, font=font)

    return img

def main():
    # Ensure output directory exists
    os.makedirs(OUTPUT_DIR, exist_ok=True)

    print("Generating Gotcha app icons...")

    # Generate all sizes
    for size in IOS_SIZES:
        img = create_icon(size)

        # Save with appropriate filename
        if size == 1024:
            filename = "AppIcon.png"
        else:
            filename = f"AppIcon-{size}.png"

        filepath = os.path.join(OUTPUT_DIR, filename)
        img.save(filepath, "PNG")
        print(f"  Created: {filename} ({size}x{size})")

    # Generate Contents.json
    contents = generate_contents_json()
    contents_path = os.path.join(OUTPUT_DIR, "Contents.json")
    with open(contents_path, 'w') as f:
        f.write(contents)
    print(f"  Updated: Contents.json")

    print("\nDone! All icons generated.")

def generate_contents_json():
    """Generate the Contents.json for Xcode asset catalog"""
    return '''{
  "images" : [
    {
      "filename" : "AppIcon-20.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "20x20"
    },
    {
      "filename" : "AppIcon-60.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "20x20"
    },
    {
      "filename" : "AppIcon-58.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "29x29"
    },
    {
      "filename" : "AppIcon-87.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "29x29"
    },
    {
      "filename" : "AppIcon-80.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "40x40"
    },
    {
      "filename" : "AppIcon-120.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "40x40"
    },
    {
      "filename" : "AppIcon-120.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "60x60"
    },
    {
      "filename" : "AppIcon-180.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "60x60"
    },
    {
      "filename" : "AppIcon-40.png",
      "idiom" : "ipad",
      "scale" : "1x",
      "size" : "20x20"
    },
    {
      "filename" : "AppIcon-40.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "20x20"
    },
    {
      "filename" : "AppIcon-29.png",
      "idiom" : "ipad",
      "scale" : "1x",
      "size" : "29x29"
    },
    {
      "filename" : "AppIcon-58.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "29x29"
    },
    {
      "filename" : "AppIcon-40.png",
      "idiom" : "ipad",
      "scale" : "1x",
      "size" : "40x40"
    },
    {
      "filename" : "AppIcon-80.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "40x40"
    },
    {
      "filename" : "AppIcon-76.png",
      "idiom" : "ipad",
      "scale" : "1x",
      "size" : "76x76"
    },
    {
      "filename" : "AppIcon-152.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "76x76"
    },
    {
      "filename" : "AppIcon-167.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "83.5x83.5"
    },
    {
      "filename" : "AppIcon.png",
      "idiom" : "ios-marketing",
      "scale" : "1x",
      "size" : "1024x1024"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}'''

if __name__ == "__main__":
    main()
