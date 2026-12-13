#! /bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --no-align --tuples-only --quiet -v ON_ERROR_STOP=1 -c"

printf "\n~~~~~ MY SALON ~~~~~\n"
printf "\nWelcome to My Salon, how can I help you?\n\n"

# Display services
while true
do
  SERVICES=$($PSQL "SELECT service_id || ') ' || name FROM services ORDER BY service_id;")

  printf '%s\n' "$SERVICES"

  read SERVICE_ID_SELECTED || exit 0

  # Validate service selection
  case "$SERVICE_ID_SELECTED" in
    ''|*[!0-9]*)
      SERVICE_NAME=""
      ;;
    *)
      SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED;")
      ;;
  esac

  if [ -n "$SERVICE_NAME" ]
  then
    break
  fi

  printf "\nI could not find that service. What would you like today?\n"
done

# Get customer phone number
printf "\nWhat's your phone number?\n"
read CUSTOMER_PHONE || exit 0

PHONE_SQL=$(printf '%s' "$CUSTOMER_PHONE" | sed "s/'/''/g")

# Find existing customer
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$PHONE_SQL';")

# Register new customer
if [ -z "$CUSTOMER_ID" ]
then
  printf "\nI don't have a record for that phone number, what's your name?\n"
  read CUSTOMER_NAME || exit 0

  NAME_SQL=$(printf '%s' "$CUSTOMER_NAME" | sed "s/'/''/g")

  $PSQL "INSERT INTO customers(phone, name) VALUES('$PHONE_SQL', '$NAME_SQL');" > /dev/null || exit 1

  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$PHONE_SQL';")
else
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id = $CUSTOMER_ID;")
fi

# Get appointment time
printf "\nWhat time would you like your %s, %s?\n" "$SERVICE_NAME" "$CUSTOMER_NAME"

read SERVICE_TIME || exit 0

TIME_SQL=$(printf '%s' "$SERVICE_TIME" | sed "s/'/''/g")

# Save appointment
$PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$TIME_SQL');" > /dev/null || exit 1

# Confirm appointment
printf "\nI have put you down for a %s at %s, %s.\n" "$SERVICE_NAME" "$SERVICE_TIME" "$CUSTOMER_NAME"

exit 0
