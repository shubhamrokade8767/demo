from flask import Flask, request, jsonify
from flask_cors import CORS
import os
from dotenv import load_dotenv
import replicate
import base64
from PIL import Image
import io
import uuid

# Load env variables
load_dotenv()

app = Flask(__name__)
CORS(app)

# ✅ API KEY
API_TOKEN = os.getenv("REPLICATE_API_TOKEN")

if not API_TOKEN:
    raise ValueError("❌ REPLICATE_API_TOKEN not found in .env")

os.environ["REPLICATE_API_TOKEN"] = API_TOKEN

MODEL_VERSION = "subhash25rawat/flux-vton:a02643ce418c0e12bad371c4adbfaec0dd1cb34b034ef37650ef205f92ad6199"


# 🔥 Convert base64 → image file
def base64_to_file(base64_str):
    image_data = base64.b64decode(base64_str)
    image = Image.open(io.BytesIO(image_data))

    filename = f"temp_{uuid.uuid4().hex}.png"
    path = os.path.join("temp", filename)

    os.makedirs("temp", exist_ok=True)
    image.save(path)

    return path


@app.route("/")
def home():
    return "Backend Running 🚀"


@app.route("/tryon", methods=["POST"])
def tryon():
    try:
        data = request.json

        user_base64 = data["user_image"]
        cloth_base64 = data["cloth_image"]

        # 🔥 Convert to files
        user_path = base64_to_file(user_base64)
        cloth_path = base64_to_file(cloth_base64)

        # 🔥 Call replicate
        output = replicate.run(
            MODEL_VERSION,
            input={
                "part": "upper_body",
                "image": open(user_path, "rb"),
                "garment": open(cloth_path, "rb"),
            }
        )

        # 🔥 Output handling
        if hasattr(output, "url"):
            result_url = output.url
        elif isinstance(output, list):
            result_url = output[0]
        else:
            result_url = str(output)

        return jsonify({
            "status": "success",
            "result_url": result_url
        })

    except Exception as e:
        return jsonify({
            "status": "error",
            "message": str(e)
        })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)