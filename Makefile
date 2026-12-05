db-up:
	docker compose up -d

db-down:
	docker compose down

psql:
	docker exec -it credit_risk_db psql -U de_user -d credit_risk