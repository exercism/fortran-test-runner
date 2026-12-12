# Synopsis:
# Find the code of each test in a Fortran test program.
#
# For each `call assert_equal(expected, actual, description)` statement whose
# description is a single string literal, print a line with the description,
# a tab, and the statement without its description:
#   total time: four layers<TAB>call assert_equal(8, total_working_time(4, 0))
# Comments are removed, and continuation lines are joined.
#
# Example:
# awk -f bin/test-code.awk lasagna_test.f90

BEGIN {
    statement = ""
    in_string = ""
}

{
    line = $0
    gsub(/\r/, "", line)
    gsub(/\t/, " ", line)

    if (statement != "") {
        # A continuation line: an optional leading & continues a token
        # without a space, as in Fortran.
        if (match(line, /^ *&/)) {
            line = substr(line, RLENGTH + 1)
            joiner = ""
        } else {
            sub(/^ +/, "", line)
            joiner = " "
        }
    } else {
        joiner = ""
    }

    line = strip_comment(line)
    sub(/ +$/, "", line)

    if (line ~ /&$/) {
        line = substr(line, 1, length(line) - 1)
        sub(/ +$/, "", line)
        statement = statement joiner line
        next
    }

    statement = statement joiner line
    report(statement)
    statement = ""
}

# The line without any ! comment, tracking strings, which can continue
# onto the next line.
function strip_comment(s,    i, c) {
    for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (in_string != "") {
            if (c == in_string) {
                in_string = ""
            }
        } else if (c == "\"" || c == "'") {
            in_string = c
        } else if (c == "!") {
            return substr(s, 1, i - 1)
        }
    }
    return s
}

function report(s,    start, i, c, quote, depth, last_comma, close_paren, description, code) {
    start = s
    sub(/^ +/, "", start)
    if (tolower(start) !~ /^call +assert_equal *\(/) {
        return
    }

    # Find the last comma and the closing parenthesis of the call's
    # arguments, skipping strings and nested parentheses.
    quote = ""
    depth = 0
    last_comma = 0
    close_paren = 0
    for (i = 1; i <= length(start); i++) {
        c = substr(start, i, 1)
        if (quote != "") {
            if (c == quote) {
                quote = ""
            }
        } else if (c == "\"" || c == "'") {
            quote = c
        } else if (c == "(") {
            depth++
        } else if (c == ")") {
            depth--
            if (depth == 0) {
                close_paren = i
                break
            }
        } else if (c == "," && depth == 1) {
            last_comma = i
        }
    }
    if (last_comma == 0 || close_paren == 0) {
        return
    }

    description = substr(start, last_comma + 1, close_paren - last_comma - 1)
    sub(/^ +/, "", description)
    sub(/ +$/, "", description)
    description = unquote(description)
    if (description == "") {
        return
    }

    code = substr(start, 1, last_comma - 1)
    sub(/ +$/, "", code)
    print description "\t" code ")"
}

# The value of a single Fortran string literal, or "" if s is anything else,
# such as a concatenation.
function unquote(s,    q, body, i, c, value) {
    q = substr(s, 1, 1)
    if ((q != "\"" && q != "'") || length(s) < 2 || substr(s, length(s), 1) != q) {
        return ""
    }
    body = substr(s, 2, length(s) - 2)
    value = ""
    for (i = 1; i <= length(body); i++) {
        c = substr(body, i, 1)
        if (c == q) {
            # Inside the literal, a quote must be doubled.
            if (substr(body, i + 1, 1) != q) {
                return ""
            }
            i++
        }
        value = value c
    }
    sub(/ +$/, "", value)
    return value
}
