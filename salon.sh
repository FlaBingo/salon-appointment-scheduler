#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=salon --tuples-only --no-align -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"

MAIN_MENU() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  SERVICES=$($PSQL "SELECT service_id, name FROM services")
  echo "$SERVICES" | while IFS='|' read SERVICE_ID NAME
  do
    echo "$SERVICE_ID) $NAME"
  done
  read SERVICE_ID_SELECTED

  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    MAIN_MENU "Please enter a service number."
  else
    SERVICE_ID=$($PSQL "SELECT service_id FROM services WHERE service_id = $SERVICE_ID_SELECTED")
  
    if [[ -z $SERVICE_ID ]]
    then
      MAIN_MENU "I could not find that service. What would you like today?"
    fi
    
    # if service_id is valid
    echo -e "\nWhat's your phone number?"

    read CUSTOMER_PHONE

    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")

    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID")

    INSERT_APPOINTMENT() {
      echo -e "\nWhat time would you like your $4, $2?"
      
      read SERVICE_TIME
      if [[ -z $SERVICE_TIME ]]
      then
        MAIN_MENU "Invalid Input"
      fi

      INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($1, $3, '$SERVICE_TIME')")

      echo -e "\nI have put you down for a $4 at $SERVICE_TIME, $2."
    }

    if [[ -z $CUSTOMER_NAME ]]
    then
      echo -e "\nI don't have a record for that phone number, what's your name?"

      read CUSTOMER_NAME

      if [[ -z $CUSTOMER_NAME ]]
      then
        MAIN_MENU "It can't be empty"
      fi

      INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")

      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")

      INSERT_APPOINTMENT $CUSTOMER_ID $CUSTOMER_NAME $SERVICE_ID $SERVICE_NAME
    else
      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
      
      INSERT_APPOINTMENT $CUSTOMER_ID $CUSTOMER_NAME $SERVICE_ID $SERVICE_NAME
    fi
  fi
}

MAIN_MENU