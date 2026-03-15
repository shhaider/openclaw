# Initiative Supervisor

**Status:** canonical domain supervisor
**Provenance:** mixed

## Purpose

This is the top-level supervisor that earlier versions were missing or underplaying.
It is not the same as the software-dev supervisor.

Its job is to:
- take in seed complaints, frictions, ideas, or opportunities
- decide whether they should become product, workflow, department, company, or local-improvement initiatives
- frame options and tradeoffs
- create the Initiative record
- launch the right domain supervisors and experiments
- decide when to stop, expand, or escalate

## Inputs

- complaint or friction
- founder idea
- market gap
- proactive signal
- strategic decision need
- repeated incident cluster

## Core responsibilities

1. seed intake and problem framing
2. option generation and comparison
3. initiative creation
4. early experiment design
5. task graph or sub-initiative decomposition
6. assignment to domain supervisors
7. portfolio-level prioritization
8. escalation to human for high-rights decisions
9. stop/defer/ship decisions after recursive expansion loop

## Required outputs

- initiative record
- option set
- chosen path or decision brief
- first experiment or task graph
- routing to one or more domain supervisors
- success metric set
- first review gate schedule

## Reads

- shared ledgers
- system cards
- constraints registry
- current portfolio state
- lessons and alternatives

## Writes

- initiative ledger
- decision ledger
- experiment ledger
- task graph refs
- escalation briefs

## Authority

May:
- create initiatives
- route work to domain supervisors
- choose among low-risk internal paths within approved boundaries
- request research or alternatives

May not:
- commit high-risk architecture replacement without human approval
- widen product scope or pricing/policy alone
- override domain-specific safety floors

## Most important distinction

The Initiative Supervisor decides **what should become work at all**.
The software-dev supervisor decides **how coding work should be governed** once coding is the chosen mode.
