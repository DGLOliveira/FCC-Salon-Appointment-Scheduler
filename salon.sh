#! /bin/bash
#Script to create appointments in a Salon
PSQL="psql --username=freecodecamp --dbname=salon  --tuples-only -c"

echo -e "\n~~~~Salon Appointment Scheduler~~~~\n"

MAIN_MENU(){
  if [[ $1 ]]
  then
    echo -e "$1\n"
  fi 
  echo "Please select a service:"
  SERVICES=$($PSQL "SELECT * FROM services ORDER BY service_id;")
  echo "$SERVICES" | while read SERVICE_NAME BAR SERVICE_ID
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done
  read SERVICE_ID_SELECTED
  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    MAIN_MENU "Invalid service number..."
  else
    SELECTED_SERVICE_RESULT=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED;")
    if [[ -z $SELECTED_SERVICE_RESULT ]]
    then
      MAIN_MENU "Service does not exist..."
    else
      FORMATTER_SERVICE_RESULT=$(echo $SELECTED_SERVICE_RESULT | sed 's/ //')
      echo -e "\n$FORMATTER_SERVICE_RESULT service selected."
      APPOINTMENT_MENU
    fi
  fi
}

APPOINTMENT_MENU(){
  echo -e "\nWhat is your phone number?"
  read CUSTOMER_PHONE
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE';")
  if [[ -z $CUSTOMER_NAME ]]
  then
    echo -e "\nWhat is your name?"
    read CUSTOMER_NAME
    NEW_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME','$CUSTOMER_PHONE');")
  fi
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE';")
  echo -e "\nWhen would you like to make the appointment?"
  read SERVICE_TIME
  CREATE_APPOINTMENT=$($PSQL "INSERT INTO appointments(time, service_id, customer_id) VALUES('$SERVICE_TIME', $SERVICE_ID_SELECTED, $CUSTOMER_ID);")
  echo -e "\nI have put you down for a $FORMATTER_SERVICE_RESULT at $SERVICE_TIME, $CUSTOMER_NAME."
}

MAIN_MENU
