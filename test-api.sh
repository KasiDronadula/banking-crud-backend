#!/bin/bash

# Online Voting System - API Testing Script
# This script tests all API endpoints

BASE_URL="http://localhost:8080/api"
POLL_ID=""
OPTION_ID=""

echo "=================================="
echo "Online Voting System - API Tests"
echo "=================================="
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print test results
print_result() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓ PASSED${NC}: $2"
    else
        echo -e "${RED}✗ FAILED${NC}: $2"
    fi
    echo ""
}

# Test 1: Create Poll
echo -e "${YELLOW}Test 1: Create Poll${NC}"
RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/polls" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Test Poll - Favorite Programming Language",
    "description": "This is a test poll",
    "endDate": null,
    "options": ["Java", "Python", "JavaScript", "C++"]
  }')

HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" -eq 201 ]; then
    POLL_ID=$(echo "$BODY" | grep -o '"id":[0-9]*' | head -1 | grep -o '[0-9]*')
    OPTION_ID=$(echo "$BODY" | grep -o '"id":[0-9]*' | sed -n '2p' | grep -o '[0-9]*')
    echo "Poll created with ID: $POLL_ID"
    echo "First option ID: $OPTION_ID"
    print_result 0 "Create Poll"
else
    echo "Response: $BODY"
    print_result 1 "Create Poll (HTTP $HTTP_CODE)"
fi

# Test 2: Get All Polls
echo -e "${YELLOW}Test 2: Get All Polls${NC}"
RESPONSE=$(curl -s -w "\n%{http_code}" "$BASE_URL/polls")
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" -eq 200 ]; then
    echo "Retrieved polls successfully"
    print_result 0 "Get All Polls"
else
    echo "Response: $BODY"
    print_result 1 "Get All Polls (HTTP $HTTP_CODE)"
fi

# Test 3: Get Active Polls
echo -e "${YELLOW}Test 3: Get Active Polls${NC}"
RESPONSE=$(curl -s -w "\n%{http_code}" "$BASE_URL/polls/active")
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" -eq 200 ]; then
    echo "Retrieved active polls successfully"
    print_result 0 "Get Active Polls"
else
    echo "Response: $BODY"
    print_result 1 "Get Active Polls (HTTP $HTTP_CODE)"
fi

# Test 4: Get Poll by ID
if [ -n "$POLL_ID" ]; then
    echo -e "${YELLOW}Test 4: Get Poll by ID${NC}"
    RESPONSE=$(curl -s -w "\n%{http_code}" "$BASE_URL/polls/$POLL_ID")
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | sed '$d')

    if [ "$HTTP_CODE" -eq 200 ]; then
        echo "Retrieved poll $POLL_ID successfully"
        print_result 0 "Get Poll by ID"
    else
        echo "Response: $BODY"
        print_result 1 "Get Poll by ID (HTTP $HTTP_CODE)"
    fi
fi

# Test 5: Cast Vote
if [ -n "$POLL_ID" ] && [ -n "$OPTION_ID" ]; then
    echo -e "${YELLOW}Test 5: Cast Vote${NC}"
    RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/votes" \
      -H "Content-Type: application/json" \
      -d "{
        \"pollId\": $POLL_ID,
        \"optionId\": $OPTION_ID,
        \"voterEmail\": \"test@example.com\",
        \"voterName\": \"Test User\"
      }")

    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | sed '$d')

    if [ "$HTTP_CODE" -eq 201 ]; then
        echo "Vote cast successfully"
        print_result 0 "Cast Vote"
    else
        echo "Response: $BODY"
        print_result 1 "Cast Vote (HTTP $HTTP_CODE)"
    fi
fi

# Test 6: Check If Voted
if [ -n "$POLL_ID" ]; then
    echo -e "${YELLOW}Test 6: Check If Voted${NC}"
    RESPONSE=$(curl -s -w "\n%{http_code}" "$BASE_URL/votes/check?pollId=$POLL_ID&voterEmail=test@example.com")
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | sed '$d')

    if [ "$HTTP_CODE" -eq 200 ]; then
        HAS_VOTED=$(echo "$BODY" | grep -o '"hasVoted":[a-z]*' | grep -o '[a-z]*$')
        echo "Has voted: $HAS_VOTED"
        if [ "$HAS_VOTED" = "true" ]; then
            print_result 0 "Check If Voted"
        else
            print_result 1 "Check If Voted (Expected true, got false)"
        fi
    else
        echo "Response: $BODY"
        print_result 1 "Check If Voted (HTTP $HTTP_CODE)"
    fi
fi

# Test 7: Duplicate Vote Prevention
if [ -n "$POLL_ID" ] && [ -n "$OPTION_ID" ]; then
    echo -e "${YELLOW}Test 7: Duplicate Vote Prevention${NC}"
    RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/votes" \
      -H "Content-Type: application/json" \
      -d "{
        \"pollId\": $POLL_ID,
        \"optionId\": $OPTION_ID,
        \"voterEmail\": \"test@example.com\",
        \"voterName\": \"Test User\"
      }")

    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | sed '$d')

    if [ "$HTTP_CODE" -eq 404 ] && echo "$BODY" | grep -q "already voted"; then
        echo "Duplicate vote correctly prevented"
        print_result 0 "Duplicate Vote Prevention"
    else
        echo "Response: $BODY"
        print_result 1 "Duplicate Vote Prevention (Expected 404 with 'already voted' message)"
    fi
fi

# Test 8: Cast Another Vote (Different User)
if [ -n "$POLL_ID" ] && [ -n "$OPTION_ID" ]; then
    echo -e "${YELLOW}Test 8: Cast Vote (Different User)${NC}"
    RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/votes" \
      -H "Content-Type: application/json" \
      -d "{
        \"pollId\": $POLL_ID,
        \"optionId\": $OPTION_ID,
        \"voterEmail\": \"another@example.com\",
        \"voterName\": \"Another User\"
      }")

    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | sed '$d')

    if [ "$HTTP_CODE" -eq 201 ]; then
        echo "Second vote cast successfully"
        print_result 0 "Cast Vote (Different User)"
    else
        echo "Response: $BODY"
        print_result 1 "Cast Vote (Different User) (HTTP $HTTP_CODE)"
    fi
fi

# Test 9: Verify Vote Count Updated
if [ -n "$POLL_ID" ]; then
    echo -e "${YELLOW}Test 9: Verify Vote Count${NC}"
    RESPONSE=$(curl -s -w "\n%{http_code}" "$BASE_URL/polls/$POLL_ID")
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | sed '$d')

    if [ "$HTTP_CODE" -eq 200 ]; then
        TOTAL_VOTES=$(echo "$BODY" | grep -o '"totalVotes":[0-9]*' | grep -o '[0-9]*')
        echo "Total votes: $TOTAL_VOTES"
        if [ "$TOTAL_VOTES" -ge 2 ]; then
            print_result 0 "Verify Vote Count"
        else
            print_result 1 "Verify Vote Count (Expected >= 2, got $TOTAL_VOTES)"
        fi
    else
        echo "Response: $BODY"
        print_result 1 "Verify Vote Count (HTTP $HTTP_CODE)"
    fi
fi

# Test 10: Close Poll
if [ -n "$POLL_ID" ]; then
    echo -e "${YELLOW}Test 10: Close Poll${NC}"
    RESPONSE=$(curl -s -w "\n%{http_code}" -X PUT "$BASE_URL/polls/$POLL_ID/close")
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | sed '$d')

    if [ "$HTTP_CODE" -eq 200 ] && echo "$BODY" | grep -q '"status":"CLOSED"'; then
        echo "Poll closed successfully"
        print_result 0 "Close Poll"
    else
        echo "Response: $BODY"
        print_result 1 "Close Poll (HTTP $HTTP_CODE)"
    fi
fi

# Test 11: Vote on Closed Poll (Should Fail)
if [ -n "$POLL_ID" ] && [ -n "$OPTION_ID" ]; then
    echo -e "${YELLOW}Test 11: Vote on Closed Poll${NC}"
    RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/votes" \
      -H "Content-Type: application/json" \
      -d "{
        \"pollId\": $POLL_ID,
        \"optionId\": $OPTION_ID,
        \"voterEmail\": \"closed@example.com\",
        \"voterName\": \"Closed Test\"
      }")

    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | sed '$d')

    if [ "$HTTP_CODE" -eq 404 ] && echo "$BODY" | grep -q "not active"; then
        echo "Vote on closed poll correctly prevented"
        print_result 0 "Vote on Closed Poll Prevention"
    else
        echo "Response: $BODY"
        print_result 1 "Vote on Closed Poll Prevention (Expected 404 with 'not active' message)"
    fi
fi

# Test 12: Get Non-Existent Poll
echo -e "${YELLOW}Test 12: Get Non-Existent Poll${NC}"
RESPONSE=$(curl -s -w "\n%{http_code}" "$BASE_URL/polls/99999")
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" -eq 404 ]; then
    echo "Non-existent poll correctly returned 404"
    print_result 0 "Get Non-Existent Poll"
else
    echo "Response: $BODY"
    print_result 1 "Get Non-Existent Poll (Expected 404, got $HTTP_CODE)"
fi

echo "=================================="
echo "Test Suite Completed"
echo "=================================="
