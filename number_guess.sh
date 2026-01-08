#!/bin/bash

#PSQL variable
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

#Clear tables for testing
#CLEAR_TABLE=$($PSQL "TRUNCATE TABLE games_data, user_data RESTART IDENTITY CASCADE")

#Randomly generate number
NUMBER=$(($RANDOM % 1000))

#Counter for guesses
GUESS_COUNT=0

#Game function
  GUESSING_GAME() {    
    #prompt for user guess
    if [[ -z $GUESS ]]
    then
      echo Guess the secret number between 1 and 1000:
      read GUESS
    else
      read GUESS
    fi

    if [[ ! $GUESS =~ ^[0-9]+$ ]]
        then
        echo That is not an integer, guess again:
        GUESSING_GAME
    else
      ((GUESS_COUNT++))
      if [[ $GUESS -gt $NUMBER ]]
        then
        echo It\'s lower than that, guess again:
        GUESSING_GAME

      elif [[ $GUESS -lt $NUMBER ]]
        then
        echo It\'s higher than that, guess again:
        GUESSING_GAME

      elif [[ $GUESS = $NUMBER ]] 
        then
        echo You guessed it in $GUESS_COUNT tries. The secret number was $NUMBER. Nice job!
        ADD_GAME=$($PSQL "INSERT INTO games_data(user_id, guesses) VALUES($USER_ID,$GUESS_COUNT)")
      fi
    fi
}

#prompt for username
echo Enter your username:
read USERNAME

#Check if user exists in the database
CHECK_USERNAME=$($PSQL "SELECT user_name FROM user_data WHERE user_name='$USERNAME'")

if [[ -z $CHECK_USERNAME ]]
  then
  #Add user to database if new user
  ADD_USER=$($PSQL "INSERT INTO user_data(user_name) VALUES ('$USERNAME')")
  USER_ID=$($PSQL "SELECT user_id FROM user_data WHERE user_name='$USERNAME'")
  echo Welcome, $USERNAME! It looks like this is your first time here.
  GUESSING_GAME

#Recurring user
else
  USER_ID=$($PSQL "SELECT user_id FROM user_data WHERE user_name='$USERNAME'")
  GAMES=$($PSQL "SELECT COUNT(*) FROM games_data WHERE user_id=$USER_ID")
  BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games_data WHERE user_id=$USER_ID")
  echo Welcome back, $USERNAME! You have played $GAMES games, and your best game took $BEST_GAME guesses.
  GUESSING_GAME
fi