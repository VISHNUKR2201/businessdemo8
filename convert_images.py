import os
from PIL import Image

images_dir = r"c:\Users\ASUS\OneDrive\Desktop\business\images"

print(f"Scanning directory: {images_dir}")

if not os.path.exists(images_dir):
    print("Error: Images directory not found!")
    exit(1)

count = 0
errors = 0

for filename in os.listdir(images_dir):
    if filename.lower().endswith(('.jpg', '.jpeg')):
        jpg_path = os.path.join(images_dir, filename)
        webp_filename = os.path.splitext(filename)[0] + ".webp"
        webp_path = os.path.join(images_dir, webp_filename)

        if os.path.exists(webp_path):
            print(f"Skipping {filename} (WebP already exists)")
            continue

        try:
            with Image.open(jpg_path) as img:
                img.save(webp_path, "WEBP", quality=85)
                print(f"Converted {filename} -> {webp_filename}")
                count += 1
        except Exception as e:
            print(f"Error converting {filename}: {e}")
            errors += 1

print("--------------------------------------------------")
print(f"Conversion complete. Converted: {count}, Errors: {errors}")
