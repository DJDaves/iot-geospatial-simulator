cat > src/web/app.py << 'EOF'
#!/usr/bin/env python3
"""
IoT Geospatial Simulator - Web Application
"""

import os
import json
import logging
from datetime import datetime
from flask import Flask, render_template, jsonify, request
from flask_cors import CORS
from flask_socketio import SocketIO
import psycopg2
from psycopg2.extras import RealDictCursor
from waitress import serve

# Configuration
app = Flask(__name__, 
            static_folder='static',
            template_folder='templates')
app.config['SECRET_KEY'] = os.environ.get('SECRET_KEY', 'dev-secret-key')
CORS(app)
socketio = SocketIO(app, cors_allowed_origins="*", async_mode='eventlet')

# Database configuration
DB_CONFIG = {
    'host': os.environ.get('DB_HOST', 'postgres'),
    'port': os.environ.get('DB_PORT', '5432'),
    'database': os.environ.get('DB_NAME', 'iot_geospatial'),
    'user': os.environ.get('DB_USER', 'postgres'),
    'password': os.environ.get('DB_PASSWORD', '')
}

# Routes
@app.route('/')
def index():
    """Main page"""
    return render_template('index.html')

@app.route('/api/health')
def health():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'timestamp': datetime.utcnow().isoformat(),
        'service': 'iot-web-ui'
    })

@app.route('/api/sensors')
def get_sensors():
    """Get all sensors"""
    try:
        conn = psycopg2.connect(**DB_CONFIG)
        with conn.cursor(cursor_factory=RealDictCursor) as cursor:
            cursor.execute("SELECT * FROM sensori ORDER BY sensor_id")
            sensors = cursor.fetchall()
        return jsonify(sensors)
    except Exception as e:
        app.logger.error(f"Database error: {e}")
        return jsonify({'error': str(e)}), 500

@app.route('/api/data/recent')
def get_recent_data():
    """Get recent sensor data"""
    try:
        conn = psycopg2.connect(**DB_CONFIG)
        with conn.cursor(cursor_factory=RealDictCursor) as cursor:
            cursor.execute("""
                SELECT * FROM sensor_data 
                ORDER BY timestamp DESC 
                LIMIT 100
            """)
            data = cursor.fetchall()
        return jsonify(data)
    except Exception as e:
        app.logger.error(f"Database error: {e}")
        return jsonify({'error': str(e)}), 500

@app.route('/api/simulation/start', methods=['POST'])
def start_simulation():
    """Start simulation"""
    # This would trigger the simulator service
    return jsonify({
        'status': 'started',
        'message': 'Simulation started',
        'timestamp': datetime.utcnow().isoformat()
    })

@app.route('/api/simulation/stop', methods=['POST'])
def stop_simulation():
    """Stop simulation"""
    return jsonify({
        'status': 'stopped',
        'message': 'Simulation stopped',
        'timestamp': datetime.utcnow().isoformat()
    })

# WebSocket events
@socketio.on('connect')
def handle_connect():
    app.logger.info('Client connected via WebSocket')

@socketio.on('disconnect')
def handle_disconnect():
    app.logger.info('Client disconnected')

# Error handlers
@app.errorhandler(404)
def not_found(error):
    return jsonify({'error': 'Not found'}), 404

@app.errorhandler(500)
def internal_error(error):
    app.logger.error(f'Server error: {error}')
    return jsonify({'error': 'Internal server error'}), 500

if __name__ == '__main__':
    # Configure logging
    logging.basicConfig(
        level=logging.INFO,
        format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
    )
    
    # Get port from environment
    port = int(os.environ.get('PORT', 8080))
    
    app.logger.info(f'Starting IoT Simulator Web UI on port {port}')
    
    # Use waitress for production
    serve(app, host='0.0.0.0', port=port)
EOF
