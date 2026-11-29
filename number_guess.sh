#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

#Generate random number between 1 and 1000
RANDOM_NUMBER=$(( RANDOM % 1000 + 1 ))

read -p "Enter your username: " USERNAME
#Wenn username nicht in datenbank
PLAYER_CHECK=$($PSQL "SELECT username FROM players WHERE username='$USERNAME'")
if [[ -z $PLAYER_CHECK ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  read -p "Guess the secret number between 1 and 1000:" GUESS
  COUNTER=1
  while [[ ! "$GUESS" =~ ^[0-9]+$ || $GUESS != $RANDOM_NUMBER ]]
  do
    if [[ ! $GUESS =~ ^[0-9]+$ ]]
    then
      read -p "That is not an integer, guess again:" GUESS
      ((COUNTER++))
    else
      if [[ $GUESS -lt $RANDOM_NUMBER ]]
      then
        read -p "It's higher than that, guess again:" GUESS
        ((COUNTER++))
      else
        read -p "It's lower than that, guess again:" GUESS
        ((COUNTER++))
      fi    
    fi
  done
  echo "You guessed it in $COUNTER tries. The secret number was $RANDOM_NUMBER. Nice job!"
  INSERT_PLAYER_RESULT=$($PSQL "INSERT INTO players(username, games_played, best_game) VALUES('$USERNAME', 1, $COUNTER)")
  exit 0
else
  PLAYER_CHECK=$($PSQL "SELECT username, games_played, best_game FROM players WHERE username='$USERNAME'")
  IFS="|" read -r USERNAME GAMES_PLAYED BEST_GAME <<< "$PLAYER_CHECK"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  read -p "Guess the secret number between 1 and 1000:" GUESS
  COUNTER=1
  while [[ ! "$GUESS" =~ ^[0-9]+$ || $GUESS != $RANDOM_NUMBER ]]
  do
    if [[ ! $GUESS =~ ^[0-9]+$ ]]
    then
      read -p "That is not an integer, guess again:" GUESS
      ((COUNTER++))
    else
      if [[ $GUESS -gt $RANDOM_NUMBER ]]
      then
        read -p "It's higher than that, guess again:" GUESS
        ((COUNTER++))
      else
        read -p "It's lower than that, guess again:" GUESS
        ((COUNTER++))
      fi    
    fi
  done
  echo "You guessed it in $COUNTER tries. The secret number was $RANDOM_NUMBER. Nice job!"
  NEW_GAMES_PLAYED=$(( GAMES_PLAYED + 1 ))
  if [[ $COUNTER -lt $BEST_GAME ]]
  then
    NEW_BEST_GAME=$COUNTER
  else
    NEW_BEST_GAME=$BEST_GAME
  fi
  UPDATE_PLAYER_RESULT=$($PSQL "UPDATE players SET games_played = $NEW_GAMES_PLAYED, best_game = $NEW_BEST_GAME WHERE username = '$USERNAME'")
  exit 0
fi

#chore
#test
#fix