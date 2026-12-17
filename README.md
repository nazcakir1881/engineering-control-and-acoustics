# Engineering Portfolio — Control Systems & Acoustics

A collection of undergraduate engineering projects focused on safety-critical control logic, system modeling, and acoustic energy harvesting.

**Author:** Naz Çakır  
**Program:** B.Sc. Industrial Engineering, Eskişehir Osmangazi University (ESOGÜ)  
**Focus Areas:** Instrumentation & Control, Systems Modeling, Acoustic Energy Harvesting

---

## 1. CODESYS Reactor Protection System (RPS) — Molten Salt Reactor Concept
**Folder:** `CODESYS_RPS_Control/`  
**Tools:** CODESYS (IEC 61131-3 Structured Text, TON/TOF timers, WebVisu, Trace)

Developed as part of my work leading the Instrumentation & Control student team in ESOGÜ's Small Modular Reactor (SMR) club. This project models an automated safety shutdown and freeze-plug/drain-tank protection system for a Molten Salt Reactor concept.

### Files & Modules
* **`PLC_PRG.st`:** Main orchestration program linking the reactor simulation, cascaded protection logic, and drain-tank monitoring blocks.
* **`FB_CascadeProtection.st`:** Multi-stage safety protection block using **2-out-of-3 (2oo3) redundant sensor voting** and **TON/TOF debounce timers** to trigger staged trips (`bScramTrip`, `bPlugCutTrip`) while filtering transient noise.
* **`FB_ReactorSim.st`:** Simplified dynamic simulation block modeling core temperature, freeze-plug temperature, melt state, and drain-tank fill level.
* **`FB_DrainMonitor.st`:** Emergency drain-tank monitoring block tracking active draining (`bDrainingActive`), high-level warning thresholds (`rTankLevel >= 85.0%`), and post-melt passive cooling status (`bSubcriticalOK`).

---

## 2. Helmholtz Resonator & Piezoelectric Acoustic Energy Harvester
**File:** `helmholtz_piezo_harvester.m`  
**Tools:** MATLAB

A lumped-parameter simulation coupling an acoustic Helmholtz resonator to a piezoelectric diaphragm to study resonant frequency tuning, cavity pressure amplification, and impedance-matched electrical power extraction across a resistive load.

### What It Computes & Plots
* Theoretical resonant frequency ($f_0$) based on neck radius, effective neck length, and cavity volume.
* Frequency sweep of amplified cavity pressure amplitude relative to incident acoustic pressure.## 3. MySQL High-Concurrency Job Engine & Task Queue
**File:** `mysql_high_concurrency_job_engine.sql`  
**Tools:** MySQL 8.0+ (InnoDB)

A database-backed task queue designed to handle concurrent background workers safely without race conditions, combining row-level locking with optimized JSON indexing.

## 3. MySQL High-Concurrency Job Engine & Task Queue
**File:** `mysql_high_concurrency_job_engine.sql`  
**Tools:** MySQL 8.0+ (InnoDB)

A database-backed task queue designed to handle concurrent background workers safely without race conditions, combining row-level locking with optimized JSON indexing.

### Key Features
* **Schema & Indexing:** Composite polling index (`status`, `priority`, `job_id`) for fast queue retrieval and a multi-valued index on JSON array attributes (`$.tags`) for efficient `MEMBER OF()` lookups.
* **Lock-Free Worker Polling:** Uses `SELECT ... FOR UPDATE SKIP LOCKED` inside an explicit transaction so multiple workers can claim pending high-priority jobs concurrently without blocking each other.
* **Atomic Audit Sync:** Updates client job counts and total spend using `INSERT ... ON DUPLICATE KEY UPDATE` with an `AS new_data` alias.
* **Execution Plan Analysis:** Includes an `EXPLAIN ANALYZE` query to inspect index usage on JSON tag searches.
