# CLAUDE.md

## Project Overview

**Élan** – Application mobile Flutter (iOS & Android) positionnée comme "le Duolingo de la lecture quotidienne". Force une discipline de lecture via notifications aléatoires, contrainte temporelle, et validation par questions de compréhension IA.

**Cible** : Lecteurs motivés mais indisciplinés (18-35 ans). Langue : français uniquement.

**Core loop** : Notification aléatoire → 30 min pour commencer → Lecture chronométrée → 3 questions QCM → Streak validé ou échoué.

## Build & Development Commands

```bash
flutter pub get              # Get dependencies
flutter run                  # Run app (debug)
flutter run -d <device_id>   # Run on specific device
flutter build apk            # Build Android
flutter build ios            # Build iOS
flutter test                 # Run all tests
flutter test test/path/to/test_file_test.dart  # Single test
flutter analyze              # Analyze code
dart format .                # Format code
```

## Architecture

**Clean Architecture** avec **Riverpod** pour le state management.

### Layer Structure
- `lib/core/` – Theme, constants, routing, utils, extensions
- `lib/data/` – Models (Firestore serialization), datasources, repository implementations
- `lib/domain/` – Entities, repository interfaces, use cases
- `lib/presentation/` – Screens, widgets, providers (par feature)

### Key Dependencies
- **Riverpod** – State management
- **GoRouter** – Navigation/routing
- **Firebase** – Auth, Firestore, Cloud Messaging, Cloud Functions
- **RevenueCat** – Subscription management
- **API Claude (Anthropic)** – Génération de questions IA (via Cloud Functions)

## Data Model (Firestore)

### users/{uid}
isPremium, streak, lastReadingDate, badgeLevel, preferredTimeStart, preferredTimeEnd, readingDuration, currentBookId, currentSegmentIndex, fcmToken, onboardingCompleted

### books/{bookId}
title, author, description, genre, segmentCount

### segments/{segmentId}
bookId, segmentIndex, text

### questions/{segmentId}
questions: [{questionText, correctAnswer, options[4]}] × 3

### readingSessions/{sessionId}
userId, segmentId, date, startedAt, completedAt, questionsCorrect, isSuccessful

### scheduledNotifications/{notifId}
userId, scheduledTime, sent, sessionStarted

## Core Business Logic

### Streak System
- Streak validé si : lecture complétée ET 3/3 bonnes réponses
- Basé sur lastReadingDate = hier (consécutivité)
- Free users : streak capé à 3
- Badges : 10, 50, 100 jours (uniquement si réponses correctes)

### Notification System
- User définit créneau [heureDebut, heureFin]
- Cloud Function cron (nuit) : génère heure random dans l'intervalle
- Cloud Function par minute : envoie les notifications dues
- Timer 30 min : si pas de session → échec

### Freemium Model
**Free** : 10 min lecture, pas de choix de livre, extraits aléatoires (pas de continuité), questions pré-générées, streak max 3, pas d'historique
**Premium** : Durée au choix, choix du livre, continuité narrative, génération IA Claude, streak illimité, historique complet

## Key Screens
1. **Onboarding** – Créneau horaire, objectif lecture, explication, notifications
2. **Home** – Streak flamme, statut du jour, settings
3. **Reading** – Texte segment, timer countdown, minimaliste
4. **Questions** – 3 QCM (4 choix), feedback immédiat
5. **Result** – Animation streak/badge, message motivant
6. **History** (premium) – Calendrier sessions, stats progression
7. **Paywall** – Comparaison mensuel/annuel, RevenueCat

## Design Principles
- Minimaliste, sérieux mais motivant
- Usage quotidien : 5-15 minutes
- Pas de feed, pas de scroll infini
- Feeling : "Aujourd'hui, j'ai lu"
- Frustration contrôlée (free) → motivation upgrade
