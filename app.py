import os
import shutil
import subprocess
import tempfile
import zipfile
from pathlib import Path
from fastapi import FastAPI, File, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

app = FastAPI(title="ScoreFlow Cloud OMR")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

AUDIVERIS_BIN = "/opt/Audiveris-5.3.1/bin/Audiveris"


@app.get("/")
def root():
    return {
        "service": "ScoreFlow Cloud OMR",
        "status": "online",
        "endpoint": "/omr",
    }


@app.post("/omr")
async def process_score(file: UploadFile = File(...)):
    temp_dir = tempfile.mkdtemp(prefix="sf_cloud_")
    try:
        safe_name = os.path.basename(file.filename or "partitura.pdf")
        input_path = os.path.join(temp_dir, safe_name)
        with open(input_path, "wb") as f:
            f.write(await file.read())

        output_dir = os.path.join(temp_dir, "out")
        os.makedirs(output_dir, exist_ok=True)

        cmd = [
            AUDIVERIS_BIN,
            "-batch",
            "-export",
            "-output",
            output_dir,
            input_path,
        ]
        result = subprocess.run(
            cmd,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            timeout=240,
        )

        mxl_files = list(Path(output_dir).rglob("*.mxl"))
        xml_files = list(Path(output_dir).rglob("*.xml"))

        musicxml_content = ""
        if mxl_files:
            with zipfile.ZipFile(mxl_files[0], "r") as zf:
                for name in zf.namelist():
                    if name.endswith(".xml") and not name.startswith("META-INF"):
                        musicxml_content = zf.read(name).decode("utf-8", errors="ignore")
                        break
        elif xml_files:
            musicxml_content = xml_files[0].read_text(encoding="utf-8", errors="ignore")

        if not musicxml_content:
            return JSONResponse(
                status_code=422,
                content={
                    "error": "No se detectaron pentagramas legibles en este PDF. Prueba activar 'Limpiar Fotocopia' o subir un PDF con mayor nitidez.",
                    "details": result.stderr[-400:],
                },
            )

        return {"status": "success", "musicxml": musicxml_content}

    except subprocess.TimeoutExpired:
        return JSONResponse(
            status_code=504,
            content={"error": "El archivo tardó demasiado en procesarse. Intenta con un PDF de 1 a 3 páginas."},
        )
    except Exception as e:
        return JSONResponse(status_code=500, content={"error": str(e)})
    finally:
        shutil.rmtree(temp_dir, ignore_errors=True)
