from flask import Flask, jsonify

# Cria a instância da aplicação Flask
app = Flask(__name__)

@app.route('/status', methods=['GET'])
def get_status():
    """
    Endpoint que retorna o status da aplicação.
    """
    return jsonify({"status": "ok"}), 200

if __name__ == '__main__':
    # Roda a aplicação na porta 80, acessível externamente
    app.run(host='0.0.0.0', port=80)