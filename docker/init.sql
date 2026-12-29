\getenv auth_pwd AUTH_DB_PASSWORD
CREATE ROLE auth_app LOGIN PASSWORD :'auth_pwd';
CREATE DATABASE authdb OWNER auth_app;
REVOKE CONNECT ON DATABASE authdb FROM PUBLIC;
GRANT CONNECT ON DATABASE authdb TO auth_app;
\getenv product_pwd PRODUCT_DB_PASSWORD
CREATE ROLE product_app LOGIN PASSWORD :'product_pwd';
CREATE DATABASE productdb OWNER product_app;
REVOKE CONNECT ON DATABASE productdb FROM PUBLIC;
GRANT CONNECT ON DATABASE productdb TO product_app;
\getenv cart_pwd CART_DB_PASSWORD
CREATE ROLE cart_app LOGIN PASSWORD :'cart_pwd';
CREATE DATABASE cartdb OWNER cart_app;
REVOKE CONNECT ON DATABASE cartdb FROM PUBLIC;
GRANT CONNECT ON DATABASE cartdb TO cart_app;
\getenv order_pwd ORDER_DB_PASSWORD
CREATE ROLE order_user LOGIN PASSWORD :'order_pwd';
CREATE DATABASE order_db OWNER order_user;
REVOKE CONNECT ON DATABASE order_db FROM PUBLIC;
GRANT CONNECT ON DATABASE order_db TO order_user;
\getenv payment_pwd PAYMENT_DB_PASSWORD
CREATE ROLE payment_app LOGIN PASSWORD :'payment_pwd';
CREATE DATABASE paymentdb OWNER payment_app;
REVOKE CONNECT ON DATABASE paymentdb FROM PUBLIC;
GRANT CONNECT ON DATABASE paymentdb TO payment_app;
