# Read the commit list first, then update the archived package.xml.
BEGIN {
    print "## Changes since " previous "\n" > markdown
}

NR == FNR {
    hash = $1
    short_hash = substr(hash, 1, 10)
    sub(/^[^ ]+ /, "")
    gsub(/&/, "\\&amp;")
    gsub(/</, "\\&lt;")
    gsub(/>/, "\\&gt;")
    notes[++count] = "- " $0 " (" short_hash ")"
    print "- " $0 " ([" short_hash "](" repo "/commit/" hash "))" > markdown
    next
}

/<date>/ { sub(/<date>.*<\/date>/, "<date>" date "</date>") }
/<version>/ { in_version = 1 }
in_version && /<release>/ {
    sub(/<release>.*<\/release>/, "<release>" version "</release>")
    updated = 1
}
/<\/version>/ { in_version = 0 }
/<notes>/ {
    print
    for (i = 1; i <= count; i++) print "\t\t" notes[i]
    in_notes = 1
}
/<\/notes>/ { in_notes = 0; done = 1 }
!in_notes { print }

END {
    if (!updated || !done) exit 1
    print "\n[Full diff](" repo "/compare/" previous "..." revision ")" > markdown
}
