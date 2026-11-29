#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=number_guess -t --no-align -c"

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

echo "Enter your username: " 
read USERNAME
PLAYER_DATA=$($PSQL "SELECT username, games_played, best_game FROM players WHERE username='$USERNAME'")

if [[ -z $PLAYER_DATA ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  GAMES_PLAYED=0
  BEST_GAME=0
  IS_NEW_PLAYER=true
else
  IFS="|" read -r DB_USERNAME GAMES_PLAYED BEST_GAME <<< "$PLAYER_DATA"
  echo "Welcome back, $DB_USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  IS_NEW_PLAYER=false
fi

echo "Guess the secret number between 1 and 1000:"
TRIES=0

while true
do
  read -r GUESS
  ((TRIES++))

  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  elif [[ $GUESS -lt $SECRET_NUMBER ]]
  then
    echo "It's higher than that, guess again:"
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  else
    break
  fi
done

if [[ $IS_NEW_PLAYER == true ]]
then
  INSERT_RESULT=$($PSQL "INSERT INTO players(username, games_played, best_game) VALUES('$USERNAME', 1, $TRIES)")
else
  NEW_GAMES_PLAYED=$(( GAMES_PLAYED + 1 ))
  if [[ -z $BEST_GAME || $BEST_GAME -eq 0 || $TRIES -lt $BEST_GAME ]]
  then
    NEW_BEST_GAME=$TRIES
  else
    NEW_BEST_GAME=$BEST_GAME
  fi
  UPDATE_RESULT=$($PSQL "UPDATE players SET games_played = $NEW_GAMES_PLAYED, best_game = $NEW_BEST_GAME WHERE username = '$USERNAME'")
fi

echo "You guessed it in $TRIES tries. The secret number was $SECRET_NUMBER. Nice job!"