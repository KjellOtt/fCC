#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -q -c"
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

echo "Enter your username:"
read USERNAME

PLAYER_ROW=$($PSQL "SELECT username, games_played, best_game FROM players WHERE username='$USERNAME'")

if [[ -z $PLAYER_ROW ]]; then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  GAMES_PLAYED=0
  BEST_GAME=""
else
  IFS="|" read -r _ GAMES_PLAYED BEST_GAME <<< "$PLAYER_ROW"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

echo "Guess the secret number between 1 and 1000:"
TRIES=0

while read GUESS; do
  if [[ ! $GUESS =~ ^[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi

  ((TRIES++))

  if [[ $GUESS -eq $SECRET_NUMBER ]]; then
    break
  elif [[ $GUESS -gt $SECRET_NUMBER ]]; then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi
done

NEW_GAMES_PLAYED=$(( GAMES_PLAYED + 1 ))
if [[ -z $BEST_GAME || $TRIES -lt $BEST_GAME ]]; then
  NEW_BEST_GAME=$TRIES
else
  NEW_BEST_GAME=$BEST_GAME
fi

if [[ -z $PLAYER_ROW ]]; then
  $PSQL "INSERT INTO players(username, games_played, best_game) VALUES('$USERNAME', $NEW_GAMES_PLAYED, $NEW_BEST_GAME)"
else
  $PSQL "UPDATE players SET games_played = $NEW_GAMES_PLAYED, best_game = $NEW_BEST_GAME WHERE username = '$USERNAME'"
fi

echo "You guessed it in $TRIES tries. The secret number was $SECRET_NUMBER. Nice job!"
