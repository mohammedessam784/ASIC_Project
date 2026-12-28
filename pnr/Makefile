#############################################################
# pnr/Makefile - Run the whole P&R flow with one command
#############################################################
# Run from inside pnr/ :
#   make            -> whole P&R flow (1_ndm ... 8_signoff)
#   make cts        -> run up to CTS (only stages that need it)
#   make from-cts   -> force re-run from CTS to the end
#   make routing GUI=1 -> run a stage and keep its GUI open
#   make reports    -> collect key reports + summary.txt
#   make clean      -> delete everything the flow generated
#   make help       -> this list
#
# How it knows what to re-run:
#   each stage writes  <stage>/run/.done  when it finishes OK.
#   A stage re-runs only if its .done is missing or older than
#   its scripts / the previous stage. Error -> no .done -> stop.
#   When a stage starts it also deletes the .done of every LATER stage,
#   so after re-running e.g. cts, routing and signoff always re-run too
#   (does not depend on file times on the shared /mnt/hgfs folder).
#############################################################

SHELL       := /bin/bash
# pipefail: a tool error is not hidden by "| tee"
.SHELLFLAGS := -o pipefail -c

GUI ?= 0
export GUI

ICC2    := icc2_shell
ICC2_LM := icc2_lm_shell
PT      := pt_shell

SETUP   := common/pnr_setup.tcl
TF      := common/FreePDK45_10m_fixed.tf
SYN_OUT := ../SYN/Results/Transceiver_netlist.v ../SYN/Results/Transceiver_netlist.sdc

STAGES  := ndm design_lib floorplan powerplan placement cts routing signoff
DIR_ndm        := 1_ndm
DIR_design_lib := 2_design_lib
DIR_floorplan  := 3_floorplan
DIR_powerplan  := 4_powerplan
DIR_placement  := 5_placement
DIR_cts        := 6_cts
DIR_routing    := 7_routing
DIR_signoff    := 8_signoff

.PHONY: all help $(STAGES) reports clean

all: signoff

# ---- short names -> stamp files -------------------------------
ndm:        1_ndm/run/.done
design_lib: 2_design_lib/run/.done
floorplan:  3_floorplan/run/.done
powerplan:  4_powerplan/run/.done
placement:  5_placement/run/.done
cts:        6_cts/run/.done
routing:    7_routing/run/.done
signoff:    8_signoff/run/.done

# ---- the stages, in order -------------------------------------
1_ndm/run/.done: 1_ndm/script/ndm.tcl 1_ndm/run/ndm_run.tcl $(SETUP) $(TF)
	@echo "==== [1/8] NDM ===="
	rm -f 2_design_lib/run/.done 3_floorplan/run/.done 4_powerplan/run/.done 5_placement/run/.done 6_cts/run/.done 7_routing/run/.done 8_signoff/run/.done
	cd 1_ndm/run && $(ICC2_LM) -f ndm_run.tcl | tee ndm.log
	touch $@

2_design_lib/run/.done: 1_ndm/run/.done 2_design_lib/script/design_lib.tcl 2_design_lib/run/design_lib_run.tcl $(SYN_OUT)
	@echo "==== [2/8] Design library ===="
	rm -f 3_floorplan/run/.done 4_powerplan/run/.done 5_placement/run/.done 6_cts/run/.done 7_routing/run/.done 8_signoff/run/.done
	cd 2_design_lib/run && $(ICC2) -f design_lib_run.tcl | tee design_lib.log
	touch $@

3_floorplan/run/.done: 2_design_lib/run/.done 3_floorplan/script/floorplan.tcl
	@echo "==== [3/8] Floorplan ===="
	rm -f 4_powerplan/run/.done 5_placement/run/.done 6_cts/run/.done 7_routing/run/.done 8_signoff/run/.done
	cd 3_floorplan/run && $(ICC2) -f floorplan_run.tcl | tee floorplan.log
	touch $@

4_powerplan/run/.done: 3_floorplan/run/.done 4_powerplan/script/powerplan.tcl
	@echo "==== [4/8] Power plan ===="
	rm -f 5_placement/run/.done 6_cts/run/.done 7_routing/run/.done 8_signoff/run/.done
	cd 4_powerplan/run && $(ICC2) -f powerplan_run.tcl | tee powerplan.log
	touch $@

5_placement/run/.done: 4_powerplan/run/.done 5_placement/script/placement.tcl
	@echo "==== [5/8] Placement ===="
	rm -f 6_cts/run/.done 7_routing/run/.done 8_signoff/run/.done
	cd 5_placement/run && $(ICC2) -f placement_run.tcl | tee placement.log
	touch $@

6_cts/run/.done: 5_placement/run/.done 6_cts/script/cts.tcl
	@echo "==== [6/8] CTS ===="
	rm -f 7_routing/run/.done 8_signoff/run/.done
	cd 6_cts/run && $(ICC2) -f cts_run.tcl | tee cts.log
	touch $@

7_routing/run/.done: 6_cts/run/.done 7_routing/script/routing.tcl
	@echo "==== [7/8] Routing ===="
	rm -f 8_signoff/run/.done
	cd 7_routing/run && $(ICC2) -f routing_run.tcl | tee routing.log
	touch $@

8_signoff/run/.done: 7_routing/run/.done 8_signoff/script/sta_post.tcl
	@echo "==== [8/8] Signoff STA (PrimeTime) ===="
	cd 8_signoff/run && $(PT) -f sta_post_run.tcl | tee sta_post.log
	touch $@

# ---- force re-run from a stage to the end ---------------------
# e.g. make from-placement  -> placement, cts, routing, signoff
from-%:
	@found=0; for s in $(STAGES); do \
	  [ "$$s" = "$*" ] && found=1; \
	  if [ $$found = 1 ]; then \
	    case $$s in ndm) d=1_ndm;; design_lib) d=2_design_lib;; floorplan) d=3_floorplan;; \
	      powerplan) d=4_powerplan;; placement) d=5_placement;; cts) d=6_cts;; \
	      routing) d=7_routing;; signoff) d=8_signoff;; esac; \
	    rm -f $$d/run/.done; \
	  fi; \
	done; \
	if [ $$found = 0 ]; then echo "Unknown stage '$*'. Use one of: $(STAGES)"; exit 1; fi
	$(MAKE) all

# ---- collect reports ------------------------------------------
reports:
	bash common/collect_reports.sh

# ---- clean ----------------------------------------------------
# Deletes ONLY what the flow generates. Scripts are kept.
clean:
	rm -rf 1_ndm/ndm
	rm -rf 2_design_lib/results 3_floorplan/results 4_powerplan/results \
	       5_placement/results 6_cts/results 7_routing/results 8_signoff/reports
	for d in 1_ndm 2_design_lib 3_floorplan 4_powerplan 5_placement 6_cts 7_routing 8_signoff; do \
	  ( cd $$d/run && rm -f .done *.log *.txt *.ems ) ; \
	done
	rm -rf summary
	@echo "Clean done (scripts and *_run.tcl kept)."

help:
	@sed -n "2,20p" $(firstword $(MAKEFILE_LIST))
