from flask import Flask, request, jsonify, abort, Response
from werkzeug.utils import secure_filename

from datetime import datetime
import uuid
from pathlib import Path
import sys
import os


# client require to have Access-Token set to this
SECRET = ["SDLOGGER_TESTTOKEN_CHANGEME123", "SDLOGGER_TESTTOKEN_CHANGEME"]

# storage path
STORAGE = "/srv/sdlogger/upload"

# 20 mb
MAX_CONTENT_LENGTH = 20 * 1024 * 1024

use_redis = False
app = Flask(__name__)
app.config['MAX_CONTENT_LENGTH'] = MAX_CONTENT_LENGTH

def upload_file(filename: str, prefix: str = "") -> Response:
    filename = secure_filename(filename)
    prefix += datetime.now().strftime("%Y-%m-%d_%H-%M-%S")
    prefix += '_' + str(uuid.uuid1())
    filename = prefix + '_' + filename
    fullpath = os.path.join(STORAGE, filename)

    with open(fullpath, 'wb') as file:
        chunk_size = 1024
        while True:
            chunk = request.stream.read(chunk_size)
            if len(chunk) == 0:
                break
            file.write(chunk)

    return jsonify({})

@app.route("/", methods=['GET', 'POST'])
def root():
    return "sdlogger uploader"

# this is the uploader for the sdlogger
@app.route("/<path:filename>", methods=['POST'])
def root_upload_file(filename):
    app.logger.info("normal upload")
    try:
        token = request.headers.get('Access-Token')
        if token not in SECRET:
            abort(403)
    except:
        abort(403)

    return upload_file(filename)

# this is in case you want a second uploader that encodes the token and filename in the URL
# this is useful if, for example, your HTTP client doesn't support setting custom headers
# this was the case in OpenWRT before version 24.10
@app.route("/upload/method2/<string:token>/<path:filename>", methods=['POST'])
def owrt23_upload_file(filename, token):
    if token not in SECRET:
        app.logger.error('%s invalid token', token)
        abort(403)

    return upload_file(filename)

if __name__ == '__main__':
    host = "127.0.0.1"
    port = 8080

    if len(sys.argv) > 1:
        host = sys.argv[1]
    if len(sys.argv) > 2:
        port = int(sys.argv[2])
    
    # TODO: check if STORAGE is available and writeable
    app.run(host=host, port=port)
