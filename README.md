# GroupReceipt

> Evidence-backed collaborative accountability platform for student teams, hackathons, academic projects, and group workflows.

## Overview

GroupReceipt is a Flutter-based mobile application designed to solve one of the biggest problems in collaborative work:

# “Who actually contributed to the project?”

Traditional group projects often suffer from:

* unequal contribution
* lack of accountability
* fake participation
* unclear ownership of tasks
* difficulty tracking actual progress

GroupReceipt introduces an evidence-backed contribution system where team members:

* join projects using a unique project code
* receive assigned tasks
* submit verifiable evidence links for completed work
* track project progress in real time
* generate shareable contribution receipts

Instead of relying on assumptions, the platform creates transparent contribution analytics using task completion data and evidence-based validation.

---

# Key Features

## Evidence-Backed Task Completion

Members cannot simply mark tasks as completed.

Each completed task requires an evidence link such as:

* GitHub repositories
* Google Docs
* Figma designs
* Canva presentations
* Drive folders
* Research references
* Deployment links

This creates a lightweight but verifiable accountability workflow.

---

## Dynamic Team Collaboration

Projects support:

* multiple members
* multiple tasks per member
* categorized task assignment
* live project progress tracking
* contribution analytics

Task categories include:

* Frontend
* Backend
* Database
* UI/UX
* Testing
* Documentation
* Deployment
* Research
* Presentation

---

## Live Analytics Dashboard

The Live Board screen provides:

* total task count
* completed vs pending tasks
* project completion rate
* top contributor analytics
* member-wise task grouping

This transforms the application from a basic task manager into an analytics-driven accountability platform.

---

## Shareable Contribution Receipt

The application generates a visual contribution receipt displaying:

* member contribution percentages
* verdict badges
* contribution progress bars
* overall project participation

Receipts can be exported and shared as images.

Verdict system:

* Carried
* Solid
* Barely There
* Ghost

---

## Session Persistence

The app uses local persistence to:

* remember joined projects
* retain member identity
* restore project sessions
* support quick project reopening

---
#Images

<img width="362" height="797" alt="image" src="https://github.com/user-attachments/assets/994cd14d-195d-4680-af63-b79255ef2b2a" />

<img width="352" height="799" alt="image" src="https://github.com/user-attachments/assets/de459f33-1704-4f02-bff2-8bb63ac9cffb" />

<img width="355" height="782" alt="image" src="https://github.com/user-attachments/assets/7387ed24-ebe8-4645-b0d3-a699567882fb" />

<img width="357" height="793" alt="image" src="https://github.com/user-attachments/assets/6486aec3-0d50-4215-9d51-b816bd6840e2" />

<img width="359" height="780" alt="image" src="https://github.com/user-attachments/assets/f30ad321-ce21-4e6c-a5b8-8d8505ed81b8" />

<img width="343" height="802" alt="image" src="https://github.com/user-attachments/assets/5445ff67-3ab7-4435-bb1d-5ca294fdf33a" />






# Real-World Use Cases

GroupReceipt can be used for:

## Academic Group Projects

Track genuine contribution in:

* final-year projects
* mini projects
* lab assignments
* research collaborations

---

## Hackathons

Organize:

* task ownership
* contribution tracking
* evidence submission
* collaborative workflows

---

## Student Teams

Useful for:

* club management
* event organization
* presentation preparation
* technical workshops

---

## Freelance & Startup Teams

Can be adapted for:

* lightweight productivity tracking
* async team collaboration
* sprint accountability
* remote task verification

---

# Tech Stack

## Frontend

* Flutter
* Dart

## Backend

* Supabase

## Local Storage

* SharedPreferences

## Additional Packages

* supabase_flutter
* screenshot
* share_plus
* url_launcher
* intl

---

# Architecture Highlights

## Lightweight Evidence System

Instead of storing large files directly inside the application, GroupReceipt uses external verifiable evidence links.

Benefits:

* lower storage overhead
* platform flexibility
* faster performance
* scalable architecture
* supports multiple evidence formats

---

## Dynamic Join-Code Workflow

Projects are accessed using dynamically generated join codes.

This enables:

* lightweight onboarding
* no mandatory authentication flow
* fast collaborative setup
* simplified team access

---

# Screens

## Home Screen

* Create Project
* Join Project
* Reopen Existing Session

## Create Project

* project metadata
* member management
* deadline setup

## Task Assignment

* categorized task allocation
* multi-task support
* member assignment

## Live Board

* live analytics
* grouped tasks
* evidence visibility
* progress tracking

## Receipt Screen

* contribution analytics
* verdict generation
* shareable receipt export

---

# Future Improvements

Potential future enhancements:

* authentication system
* real-time collaboration
* push notifications
* file upload support
* admin moderation
* cloud-hosted receipts
* role-based permissions
* leaderboard history

---

# Why This Project Stands Out

Unlike traditional task-management student projects, GroupReceipt focuses on:

* contribution transparency
* accountability analytics
* evidence-backed validation
* collaborative productivity tracking
* real-world group project pain points

The project combines:

* mobile app development
* backend integration
* state persistence
* analytics logic
* collaborative workflows
* shareable reporting

into a complete end-to-end application.

---

# Developed Using

* Flutter
* Dart
* Supabase
* Android Studio
* VS Code

---

# Author

Sakshi Desai
