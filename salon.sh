#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"


#Intro
echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"


#Menu
MAIN_MENU() {
  CHOICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id" | sed 's/|/) /')
  echo "$CHOICES"


  #Ask for choice
  read SERVICE_ID_SELECTED
  CHOICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")

  #If choice does not exist
  if [ "$CHOICE_NAME" = "" ]
  then
    #Tell user and rerun menu
    echo -e "\nI could not find that service. What would you like today?\n"
    MAIN_MENU
  else
    #Save user phone number
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE

    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")

    #If customer name is not found for that phone
    if [ "$CUSTOMER_NAME" = "" ]
    then
      #Get user name
      echo -e "\nI don't have a record for that phone number, what's your name?"
      read CUSTOMER_NAME
      CUSTOMER_INSERTION=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
    fi

    #Get the newly created ID
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")

    #Get time for appt
    echo -e "\nWhat time would you like your $CHOICE_NAME, $CUSTOMER_NAME?"
    read SERVICE_TIME

    #Insert the appt
    APPOINTMENT_INSERTION=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

    #Tell user what they chose
    echo -e "\nI have put you down for a $CHOICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
  fi
}

#Call menu for first time
MAIN_MENU