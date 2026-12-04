# Actual Budget CLI (@actual-app/cli) reads ACTUAL_* from the environment.
# Secrets live in ~/.actual.env (KEY=value lines), kept out of this repo.
if test -r ~/.actual.env
    for line in (string replace -r '\r$' '' < ~/.actual.env | string match -rv '^\s*(#|$)')
        set -l kv (string split -m1 = -- $line)
        test (count $kv) -eq 2; and set -gx $kv[1] (string trim -c '"\'' -- $kv[2])
    end
end
