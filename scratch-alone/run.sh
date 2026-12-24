have_go() { return 0; }
step() { echo "== $*"; }
export GOTOOLCHAIN=local GOPROXY=off GOWORK=off GOFLAGS=
. ./go-out-step.sh
echo "STEP-EXIT $?"
