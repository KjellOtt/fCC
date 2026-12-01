#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=salon --no-align --tuples-only -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo "Welcome to My Salon, how can I help you?"

DISPLAY_SERVICES() {
  SERVICES_OFFERED=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")
  while IFS="|" read SERVICE_ID SERVICE_NAME; do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done <<< "$SERVICES_OFFERED"
}

DISPLAY_SERVICES

while true; do
  if ! read SERVICE_ID_SELECTED; then
    exit 0
  fi

  SERVICE_ID_CLEAN=$(echo "$SERVICE_ID_SELECTED" | sed -E 's/^ *| *$//g')

  if [[ ! $SERVICE_ID_CLEAN =~ ^[0-9]+$ ]]; then
    echo -e "\nI could not find that service. What would you like today?"
    DISPLAY_SERVICES
    continue
  fi

  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = '$SERVICE_ID_CLEAN'")
  SERVICE_NAME_CLEAN=$(echo "$SERVICE_NAME" | sed -E 's/^ *| *$//g')

  if [[ -z $SERVICE_NAME_CLEAN ]]; then
    echo -e "\nI could not find that service. What would you like today?"
    DISPLAY_SERVICES
    continue
  fi

  break
done

echo -e "\nWhat's your phone number?"
if ! read CUSTOMER_PHONE; then
  exit 0
fi
CUSTOMER_PHONE_CLEAN=$(echo "$CUSTOMER_PHONE" | sed -E 's/^ *| *$//g')

CUSTOMER_INFO=$($PSQL "SELECT customer_id, name FROM customers WHERE phone = '$CUSTOMER_PHONE_CLEAN'")

if [[ -z $CUSTOMER_INFO ]]; then
  echo -e "\nI don't have a record for that phone number, what's your name?"
  if ! read CUSTOMER_NAME; then
    exit 0
  fi
  CUSTOMER_NAME_CLEAN=$(echo "$CUSTOMER_NAME" | sed -E 's/^ *| *$//g')

  INSERT_CUSTOMER=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE_CLEAN', '$CUSTOMER_NAME_CLEAN')")
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE_CLEAN'")
else
  CUSTOMER_ID=$(echo "$CUSTOMER_INFO" | cut -d'|' -f1)
  CUSTOMER_NAME=$(echo "$CUSTOMER_INFO" | cut -d'|' -f2)
  CUSTOMER_NAME_CLEAN=$(echo "$CUSTOMER_NAME" | sed -E 's/^ *| *$//g')
fi

CUSTOMER_ID_CLEAN=$(echo "$CUSTOMER_ID" | sed -E 's/^ *| *$//g')

echo -e "\nWhat time would you like your $SERVICE_NAME_CLEAN, $CUSTOMER_NAME_CLEAN?"
if ! read SERVICE_TIME; then
  exit 0
fi
SERVICE_TIME_CLEAN=$(echo "$SERVICE_TIME" | sed -E 's/^ *| *$//g')

INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES('$CUSTOMER_ID_CLEAN', '$SERVICE_ID_CLEAN', '$SERVICE_TIME_CLEAN')")

echo -e "\nI have put you down for a $SERVICE_NAME_CLEAN at $SERVICE_TIME_CLEAN, $CUSTOMER_NAME_CLEAN."
exit 0
