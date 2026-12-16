#!/usr/bin/env bash
cd "$(dirname "$0")/.." || exit 1
mkdir -p .git/hooks
cat > .git/hooks/pre-commit <<'EOF'
#!/usr/bin/env bash
exec "$(git rev-parse --show-toplevel)/scripts/check-repo.sh"
EOF
chmod +x .git/hooks/pre-commit
echo "Hook pre-commit installe."
