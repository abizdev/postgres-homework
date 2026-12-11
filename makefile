PHIONY: init

make init:
	docker exec -it postgres-homework psql -U postgres -d homework -f /sql/init-query.sql