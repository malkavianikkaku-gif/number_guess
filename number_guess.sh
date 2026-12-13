#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

echo "Enter your username:"
read USERNAME

USER_ROW=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME';")

if [[ -z $USER_ROW ]]; then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  $PSQL "INSERT INTO users(username) VALUES('$USERNAME');" > /dev/null
  USER_ROW=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME';")
  IFS="|" read USER_ID GAMES_PLAYED BEST_GAME <<< "$USER_ROW"
else
  IFS="|" read USER_ID GAMES_PLAYED BEST_GAME <<< "$USER_ROW"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

echo "Guess the secret number between 1 and 1000:"
TRIES=0

while true; do
  read GUESS
  TRIES=$((TRIES + 1))

  if [[ ! $GUESS =~ ^[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
  elif (( GUESS > SECRET_NUMBER )); then
    echo "It's lower than that, guess again:"
  elif (( GUESS < SECRET_NUMBER )); then
    echo "It's higher than that, guess again:"
  else
    NEW_GAMES=$((GAMES_PLAYED + 1))
    if [[ -z $BEST_GAME || $TRIES -lt $BEST_GAME ]]; then
      NEW_BEST=$TRIES
    else
      NEW_BEST=$BEST_GAME
    fi
    $PSQL "UPDATE users SET games_played = $NEW_GAMES, best_game = $NEW_BEST WHERE user_id = $USER_ID;" > /dev/null
    echo "You guessed it in $TRIES tries. The secret number was $SECRET_NUMBER. Nice job!"
    break
  fi
done