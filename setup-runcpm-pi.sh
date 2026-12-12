#!/bin/sh
# Build RunCPM on Raspberry Pi OS (or any Linux) and set up CP/M drives.
# A: = RunCPM master disk, B: = DEC Professional PRO-CP/M-80 v1.1 system disk files
set -eu

DEST="${1:-$HOME/runcpm}"
HERE="$(cd "$(dirname "$0")" && pwd)"

for cmd in git gcc make unzip; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Missing: $cmd"
        echo "Install with: sudo apt update && sudo apt install -y git build-essential unzip"
        exit 1
    fi
done

if [ ! -d "$DEST/src/.git" ]; then
    git clone --depth 1 https://github.com/akirayan/RunCPM.git "$DEST/src"
fi

cd "$DEST/src/RunCPM"
case "$(uname -s)" in
    Darwin) make macosx build ;;
    *)      make posix build ;;
esac

mkdir -p "$DEST/A/0" "$DEST/B/0"
cp RunCPM "$DEST/RunCPM"
unzip -o -q "$HERE/A0.zip" -d "$DEST/A/0"
cp "$HERE"/B/0/* "$DEST/B/0/"

cat > "$DEST/run-cpm.sh" <<'EOF'
#!/bin/sh
cd "$(dirname "$0")"
exec ./RunCPM
EOF
chmod +x "$DEST/run-cpm.sh"

echo
echo "Done. Start CP/M with:"
echo "  $DEST/run-cpm.sh"
echo "Then try:  DIR B:   /   B:   /   STAT   /   PIP"
echo "Exit CP/M with the EXIT command (on A:)."
