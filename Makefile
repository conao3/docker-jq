TAG ?= latest
JQ_VER ?= 1.8.2

.PHONY: build test push

build: Dockerfile jq-checksums.txt
	docker build --platform linux/amd64 --build-arg "JQ_VER=$(JQ_VER)" -t "conao3/jq:$(TAG)" .

test: build
	bash tests/smoke.sh "conao3/jq:$(TAG)" "$(JQ_VER)"

push: build
	docker push "conao3/jq:$(TAG)"
