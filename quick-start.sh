#!/bin/bash
# Quick start IoT Simulator

echo "🚀 Avvio IoT Geospatial Simulator..."

# Crea .env se non esiste
if [ ! -f .env ]; then
    echo "📝 Creazione .env da template..."
    cp .env.example .env
    echo "⚠️  Modifica .env con le tue password!"
    exit 1
fi

# Avvia Docker
docker-compose up -d

echo ""
echo "✅ Servizi avviati!"
echo ""
echo "🌐 Accesso:"
echo "   PostgreSQL: localhost:${POSTGRES_PORT:-5432}"
echo "   n8n:        http://localhost:${N8N_PORT:-5678}"
echo ""
echo "📋 Comandi utili:"
echo "   docker-compose logs -f    # Mostra logs"
echo "   docker-compose down       # Ferma servizi"
