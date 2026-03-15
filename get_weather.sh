#!/bin/bash

# Configuration
LATITUDE="-33.8269"
LONGITUDE="151.0745"
TIMEZONE="Australia/Sydney"
API_URL="https://api.open-meteo.com/v1/forecast"

# Funny bold titles
TITLES=(
  "**The Sky's Current Mood Swing**"
  "**Weather Report: Because You Asked Again**"
  "**Forecasting the Inevitable**"
  "**Atmospheric Shenanigans Unveiled**"
  "**Your Daily Dose of Cloud Gossip**"
)

# Snarky quotes
QUOTES=(
  "Remember, the weather isn't personal. It just feels that way."
  "Predicting the future is easy. Being right is the hard part."
  "Some days you're the thermostat, some days you're the thermometer."
  "Nature's way of reminding you who's boss."
  "It's not just a temperature; it's a lifestyle."
)

# Function to get a random element from an array
random_element() {
  local arr=("${!1}")
  echo "${arr[$(( RANDOM % ${#arr[@]} ))]}"
}

# --- API Call 1: Current and Hourly Forecast ---
WEATHER_DATA_CURRENT_HOURLY=$(curl -s "${API_URL}?latitude=${LATITUDE}&longitude=${LONGITUDE}&current=temperature_2m,apparent_temperature,relative_humidity_2m,precipitation_probability,uv_index,weather_code&hourly=temperature_2m&timezone=${TIMEZONE}&forecast_days=1")

# Check if data was fetched successfully
if [ $? -ne 0 ] || [ -z "$WEATHER_DATA_CURRENT_HOURLY" ] || echo "$WEATHER_DATA_CURRENT_HOURLY" | grep -q "\"error\":true"; then
  echo "**Ninja Butler Weather Report: Error Fetching Current/Hourly Data**"
  echo "――――――――――"
  echo "**My apologies, Master. It seems even I cannot command the internet to behave perfectly. Try again, or perhaps consult a pigeon.**"
  exit 1
fi

# Parse current weather data
CURRENT_TEMP=$(echo "$WEATHER_DATA_CURRENT_HOURLY" | jq -r ".current.temperature_2m")
FEELS_LIKE_TEMP=$(echo "$WEATHER_DATA_CURRENT_HOURLY" | jq -r ".current.apparent_temperature")
HUMIDITY=$(echo "$WEATHER_DATA_CURRENT_HOURLY" | jq -r ".current.relative_humidity_2m")
PRECIP_PROB=$(echo "$WEATHER_DATA_CURRENT_HOURLY" | jq -r ".current.precipitation_probability")
UV_INDEX=$(echo "$WEATHER_DATA_CURRENT_HOURLY" | jq -r ".current.uv_index")
WEATHER_CODE=$(echo "$WEATHER_DATA_CURRENT_HOURLY" | jq -r ".current.weather_code")

# Get hourly data arrays
HOURLY_TIMES=($(echo "$WEATHER_DATA_CURRENT_HOURLY" | jq -r ".hourly.time[]"))
HOURLY_TEMPS=($(echo "$WEATHER_DATA_CURRENT_HOURLY" | jq -r ".hourly.temperature_2m[]"))

# Find the closest hourly time to now to represent the current time for processing
CURRENT_HOUR_INDEX=-1
CURRENT_UNIX_TIME=$(date +%s)
MIN_TIME_DIFF=999999999 # A large number

for i in "${!HOURLY_TIMES[@]}"; do
  HOURLY_UNIX_TIME=$(date -j -f "%Y-%m-%dT%H:%M" "${HOURLY_TIMES[$i]}" +%s)
  TIME_DIFF=$(( CURRENT_UNIX_TIME - HOURLY_UNIX_TIME ))
  # We want the closest past or current hour
  if (( TIME_DIFF >= 0 )) && (( TIME_DIFF < MIN_TIME_DIFF )); then
    MIN_TIME_DIFF=$TIME_DIFF
    CURRENT_HOUR_INDEX=$i
  fi
done

if [ "$CURRENT_HOUR_INDEX" -ne -1 ]; then
  CURRENT_WEATHER_TIME_FOR_PARSING="${HOURLY_TIMES[$CURRENT_HOUR_INDEX]}"
else
  CURRENT_WEATHER_TIME_FOR_PARSING="$(date -j -f "%Y-%m-%dT%H:00" "$(date +"%Y-%m-%dT%H:00")")" # Fallback to current hour if no match
fi

CURRENT_HOUR_OF_DAY=$(date -j -f "%Y-%m-%dT%H:%M" "$CURRENT_WEATHER_TIME_FOR_PARSING" +"%H")

# --- API Call 2: Daily Forecast for tomorrow ---
WEATHER_DATA_DAILY=$(curl -s "${API_URL}?latitude=${LATITUDE}&longitude=${LONGITUDE}&daily=temperature_2m_max,temperature_2m_min,weather_code&timezone=${TIMEZONE}&forecast_days=2")

if [ $? -ne 0 ] || [ -z "$WEATHER_DATA_DAILY" ] || echo "$WEATHER_DATA_DAILY" | grep -q "\"error\":true"; then
  echo "**Ninja Butler Weather Report: Error Fetching Daily Data**"
  echo "――――――――――"
  echo "**My apologies, Master. It seems even I cannot command the internet to behave perfectly. Try again, or perhaps consult a pigeon.**"
  # We'll continue with current/hourly if daily fails, just won't show daily forecast
  DAILY_MAX_TEMPS=("N/A")
  DAILY_MIN_TEMPS=("N/A")
  DAILY_WEATHER_CODES=("N/A")
  DAILY_TIMES=("$(date -v+1d +"%Y-%m-%dT%H:00")") # Fallback for tomorrow's date
else
  DAILY_TIMES=($(echo "$WEATHER_DATA_DAILY" | jq -r ".daily.time[]"))
  DAILY_MAX_TEMPS=($(echo "$WEATHER_DATA_DAILY" | jq -r ".daily.temperature_2m_max[]"))
  DAILY_MIN_TEMPS=($(echo "$WEATHER_DATA_DAILY" | jq -r ".daily.temperature_2m_min[]"))
  DAILY_WEATHER_CODES=($(echo "$WEATHER_DATA_DAILY" | jq -r ".daily.weather_code[]"))
fi


# Open-Meteo weather codes to emoji mapping (simplified)
get_weather_emoji() {
  local code="$1"
  case "$code" in
    0) echo "☀️" ;; # Clear sky
    1|2|3) echo "🌤️" ;; # Mainly clear, partly cloudy, overcast
    45|48) echo "🌫️" ;; # Fog, depositing rime fog
    51|53|55) echo "🌧️" ;; # Drizzle
    56|57) echo "🌧️" ;; # Freezing Drizzle
    61|63|65) echo "☔" ;; # Rain
    66|67) echo "☔" ;; # Freezing Rain
    71|73|75) echo "🌨️" ;; # Snow fall
    77) echo "❄️" ;; # Snow grains
    80|81|82) echo "⛈️" ;; # Rain showers
    85|86) echo "🌨️" ;; # Snow showers
    95) echo "🌩️" ;; # Thunderstorm
    96|99) echo "⚡" ;; # Thunderstorm with hail
    *) echo "❓" ;; # Unknown
  esac
}

# Temperature-based condition emoji (from prompt)
get_temp_emoji() {
  local temp="$1"
  if [ "$temp" == "N/A" ]; then echo "❓"; return; fi # Handle N/A case
  if (( $(echo "$temp > 30" | bc -l) )); then
    echo "🥵"
  elif (( $(echo "$temp >= 25" | bc -l) )); then
    echo "😎"
  elif (( $(echo "$temp >= 20" | bc -l) )); then
    echo "🙂"
  elif (( $(echo "$temp >= 15" | bc -l) )); then
    echo "🧥"
  else
    echo "🥶"
  fi
}

# UV Index risk mapping
get_uv_risk() {
  local uv="$1"
  if [ "$uv" == "N/A" ]; then echo "N/A"; return; fi
  if (( $(echo "$uv >= 11" | bc -l) )); then
    echo "Extreme"
  elif (( $(echo "$uv >= 8" | bc -l) )); then
    echo "Very High"
  elif (( $(echo "$uv >= 6" | bc -l) )); then
    echo "High"
  elif (( $(echo "$uv >= 3" | bc -l) )); then
    echo "Moderate"
  else
    echo "Low"
  fi
}

# Clothing recommendation (simplified)
get_clothing_recommendation() {
  local temp="$1"
  if [ "$temp" == "N/A" ]; then echo "a stylish enigma"; return; fi
  if (( $(echo "$temp > 30" | bc -l) )); then
    echo "👕 white linen shirt, 🩳 shorts, 🕶️ sunglasses"
  elif (( $(echo "$temp >= 25" | bc -l) )); then
    echo "👕 t-shirt, 🩳 shorts/skirt, 🕶️ sunglasses"
  elif (( $(echo "$temp >= 20" | bc -l) )); then
    echo "👕 light shirt, 👖 jeans/pants, 🧥 light jacket"
  elif (( $(echo "$temp >= 15" | bc -l) )); then
    echo "🧶 sweaters, 🧥 jacket, 👖 long pants"
  else
    echo "🧤 warm layers, 🧥 heavy jacket, 🧢 beanie, 🧣 gloves"
  fi
}

# Build dynamic forecast string for upcoming times
FORECAST_TIMES_OUTPUT=""

# Helper function to get forecast for a specific hour
get_hourly_forecast_at_hour() {
  local target_hour="$1"
  local forecast_emoji=""
  local forecast_temp=""

  for i in "${!HOURLY_TIMES[@]}"; do
    HOUR_ONLY=$(date -j -f "%Y-%m-%dT%H:%M" "${HOURLY_TIMES[$i]}" +"%H")
    if [ "$HOUR_ONLY" -eq "$target_hour" ]; then
      forecast_temp="${HOURLY_TEMPS[$i]}"
      # We don't have hourly weather codes from the new API call for this, so we'll use a general emoji for now
      if [ "$target_hour" -ge 6 ] && [ "$target_hour" -lt 12 ]; then
        forecast_emoji="☀️" # Morning
      elif [ "$target_hour" -ge 12 ] && [ "$target_hour" -lt 18 ]; then
        forecast_emoji="🌤️" # Afternoon
      else
        forecast_emoji="🌙" # Night
      fi
      echo "${forecast_emoji} ${forecast_temp}°C"
      return
    fi
  done
  echo "" # Return empty if not found
}


# 6 AM (Morning)
if (( CURRENT_HOUR_OF_DAY < 6 )); then
  FORECAST_MORNING=$(get_hourly_forecast_at_hour 6)
  if [ -n "$FORECAST_MORNING" ]; then
    FORECAST_TIMES_OUTPUT+="Morning: ${FORECAST_MORNING}"
  fi
fi

# 2 PM (Afternoon)
if (( CURRENT_HOUR_OF_DAY < 14 )); then
  FORECAST_AFTERNOON=$(get_hourly_forecast_at_hour 14)
  if [ -n "$FORECAST_AFTERNOON" ]; then
    if [ -n "$FORECAST_TIMES_OUTPUT" ]; then
      FORECAST_TIMES_OUTPUT+=" → "
    fi
    FORECAST_TIMES_OUTPUT+="Afternoon: ${FORECAST_AFTERNOON}"
  fi
fi

# 9 PM (Night)
if (( CURRENT_HOUR_OF_DAY < 21 )); then
  FORECAST_NIGHT=$(get_hourly_forecast_at_hour 21)
  if [ -n "$FORECAST_NIGHT" ]; then
    if [ -n "$FORECAST_TIMES_OUTPUT" ]; then
      FORECAST_TIMES_OUTPUT+=" → "
    fi
    FORECAST_TIMES_OUTPUT+="Night: ${FORECAST_NIGHT}"
  fi
fi


# Generate final output
FUNNY_TITLE=$(random_element TITLES[@])
SNARKY_QUOTE=$(random_element QUOTES[@])
TEMP_EMOJI=$(get_temp_emoji "$CURRENT_TEMP")
UV_RISK=$(get_uv_risk "$UV_INDEX")
CLOTHING_REC=$(get_clothing_recommendation "$CURRENT_TEMP")

echo "$FUNNY_TITLE"
echo ""

echo "${TEMP_EMOJI} ${CURRENT_TEMP}°C feels like $(get_temp_emoji "$FEELS_LIKE_TEMP") ${FEELS_LIKE_TEMP}°C"
echo "💧 Humidity: ${HUMIDITY}%"
echo "☀️ UV: ${UV_INDEX} (${UV_RISK})"

if [ -n "$FORECAST_TIMES_OUTPUT" ]; then
  echo "$FORECAST_TIMES_OUTPUT"
fi

echo "🌧️ Rain: ${PRECIP_PROB}%"
echo "👗 Wear: ${CLOTHING_REC}"



echo "**\"$SNARKY_QUOTE\"**"
