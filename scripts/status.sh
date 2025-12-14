#!/bin/bash
echo "📊 IoT Simulator Status"
echo "======================"
docker-compose ps
echo ""
echo "🌐 Service URLs:"
echo "   Web UI:      http://localhost:8080"
echo "   n8n:         http://localhost:5678"
echo "   PostgreSQL:  localhost:5432"
