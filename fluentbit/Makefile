BUILDDIR=$(CURDIR)
registry_url ?= quay.io
image_name = ${registry_url}/platform9/percona-xtradb-cluster-operator
DOCKERFILE?=$(BUILDDIR)/Dockerfile
image_tag = v1.16.1-pf9-ipv6-logcollector-fluentbit3.2.2-dec26
# PCD-11450: new tag for the /tmp flock fix; it does not overwrite the -flaco prod image
PF9_TAG=$(image_name):${image_tag}
DOCKERARGS=
ifdef HTTP_PROXY
	DOCKERARGS += --build-arg http_proxy=$(HTTP_PROXY)
endif
ifdef HTTPS_PROXY
	DOCKERARGS += --build-arg https_proxy=$(HTTPS_PROXY)
endif

pf9-image: | $(BUILDDIR) ; $(info Building Docker image for pf9 Repo...) @ ## Build percona operator logcollector image
	@docker build -t $(PF9_TAG) -f $(DOCKERFILE)  $(CURDIR) $(DOCKERARGS)
	echo ${PF9_TAG} > $(BUILDDIR)/container-tag

pf9-push: 
	docker login
	docker push $(PF9_TAG)\
	&& docker rmi $(PF9_TAG)
