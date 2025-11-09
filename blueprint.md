# Health Monitoring App Blueprint

## Overview

A Flutter-based mobile application designed to help users track their health, set medication reminders, and get useful health tips. The app is designed with a clean, modern interface and offline capabilities to ensure a seamless user experience.

## Features

### 1. Dashboard

- **Purpose:** Provide an at-a-glance view of the user's latest health metrics.
- **Implemented Features:**
    - Displays the most recent readings for key metrics like Heart Rate, Blood Pressure, and Blood Sugar.
    - Highlights critical readings to draw the user's attention.
    - Includes a floating action button for quickly adding new health data.

### 2. Health Data Logging

- **Purpose:** Allow users to manually enter their health readings.
- **Implemented Features:**
    - A dedicated screen for inputting various health metrics.
    - Pre-defined input forms for Blood Pressure (Systolic/Diastolic), Blood Sugar (with context like Fasting/Post-meal), and Weight.

### 3. Offline Support

- **Purpose:** Ensure users can save health readings even without an internet connection.
- **Implemented Features:**
    - New readings are saved to a local queue when the device is offline.
    - The queue is automatically synced with the main data store when the connection is restored.

### 4. Medication Reminders

- **Purpose:** Help users remember to take their medications on time.
- **Implemented Features:**
    - A screen to view all scheduled medication reminders.
    - An "Add Reminder" screen where users can set the medication name, dosage, time, and frequency (daily/weekly).
    - Utilizes local notifications to alert users even when the app is not running.

### 5. Health Tips

- **Purpose:** Provide users with valuable and relevant health advice.
- **Implemented Features:**
    - A dedicated screen displaying a list of health tips.
    - Each tip includes a title, content, and a condition tag (e.g., Nutrition, Fitness).

### 6. User Profile

- **Purpose:** A placeholder for future user-specific settings and information.
- **Implemented Features:**
    - A basic screen accessible from the main navigation.

### 7. Navigation

- **Purpose:** Provide intuitive navigation between the app's main sections.
- **Implemented Features:**
    - A bottom navigation bar with icons for Dashboard, Reminders, Tips, and Profile.

## Design and Style

- **Theme:** A modern and clean design with a focus on readability and ease of use.
- **Color Scheme:** A color scheme based on `Colors.deepPurple` for a calming and professional feel.
- **Typography:** Clear and legible fonts for all text elements.
- **Iconography:** Material Design icons for navigation and actions.
- **Layout:** Consistent use of cards and lists for a structured and organized presentation of information.

## Current Plan

The current plan is to finalize the implementation of the above features and ensure the app is stable and bug-free.
