#! /bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"

MENU() {
  if [[ $1 ]]
  then
    echo -e "\nI could not find that service. What would you like today?"
  else
    echo -e "Welcome to My Salon, how can I help you?\n" 
  fi

  SERVICES=$($PSQL "SELECT * FROM services")
  echo "$SERVICES" | while read ID BAR SERVICE
  do
    # Trim whitespace for display
    echo -e "$ID) $SERVICE"
  done

  read SERVICE_ID_SELECTED
  # Trim input service ID
  SERVICE_ID_SELECTED=$(echo "$SERVICE_ID_SELECTED" | sed -e 's/^ *//' -e 's/ *$//')

  SERVICE=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
  # Trim service name
  SERVICE=$(echo "$SERVICE" | sed -e 's/^ *//' -e 's/ *$//')

  if [[ -z $SERVICE ]]
  then
    MENU "not"
    return  # Stop execution after invalid service
  fi

  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE
  # Trim phone number
  CUSTOMER_PHONE=$(echo "$CUSTOMER_PHONE" | sed -e 's/^ *//' -e 's/ *$//')

  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
  # Trim customer ID
  CUSTOMER_ID=$(echo "$CUSTOMER_ID" | sed -e 's/^ *//' -e 's/ *$//')
  
  if [[ -z $CUSTOMER_ID ]]
  then
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME
    # Trim customer name
    CUSTOMER_NAME=$(echo "$CUSTOMER_NAME" | sed -e 's/^ *//' -e 's/ *$//')
    INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
    # Get new customer ID
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
    CUSTOMER_ID=$(echo "$CUSTOMER_ID" | sed -e 's/^ *//' -e 's/ *$//')
  else
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id = $CUSTOMER_ID")
    # Trim existing customer name
    CUSTOMER_NAME=$(echo "$CUSTOMER_NAME" | sed -e 's/^ *//' -e 's/ *$//')
  fi

  # Fix space in prompt
  echo -e "\nWhat time would you like your $SERVICE, $CUSTOMER_NAME?"
  read SERVICE_TIME
  # Trim service time
  SERVICE_TIME=$(echo "$SERVICE_TIME" | sed -e 's/^ *//' -e 's/ *$//')
  
  INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

  # Fix space in output message
  echo -e "\nI have put you down for a $SERVICE at $SERVICE_TIME, $CUSTOMER_NAME."
}

MENU
