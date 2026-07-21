# KOKOFriends

![Objective-C](https://img.shields.io/badge/Objective--C-438EFF)
![UIKit](https://img.shields.io/badge/UIKit-iOS-lightgrey)
![Architecture](https://img.shields.io/badge/Architecture-MVVM-34C759)
![iOS](https://img.shields.io/badge/iOS-16.6%2B-orange)

An implementation of the KOKO Friends iOS interview assignment using **Objective-C**, **UIKit**, and **MVVM**.

## Demo

<p align="center">
</p>

<p align="center">
  <a href="Demo/KOKOFriends-Demo.mp4">View the full demo video</a>
</p>

## Screenshots

<table>
  <tr>
    <th>No Friends</th>
    <th>Friends</th>
    <th>Friends with Invitations</th>
  </tr>
  <tr>
    <td><img src="Demo/Empty.png" width="250" alt="No friends state"></td>
    <td><img src="Demo/Friends.png" width="250" alt="Friend list state"></td>
    <td><img src="Demo/Invitation.png" width="250" alt="Friend invitations state"></td>
  </tr>
</table>

## Required UI States

The project implements the three states required by the assignment:

1. **No Friends** — displays the empty state from `friend4.json`.
2. **Friends without Invitations** — merges `friend1.json` and `friend2.json` while keeping the invitation section hidden.
3. **Friends with Invitations** — displays the friend list and invitation section from `friend3.json`.

## Demo Flow

```text
Launch
  ↓
No Friends
  ↓ Tap Add Friend
Friends without Invitations
  ↓ Pull to Refresh
Friends with Invitations
  ↓ Pull to Refresh
No Friends
```

## Features

- MVVM architecture
- UIKit with programmatic Auto Layout
- Friend-list search
- Pull to refresh
- Expandable invitation section
- Reusable cells, header, and loading view
- JSON parsing and duplicate-friend merging
- Centralized API endpoint configuration

## Architecture

```text
ViewController
     │
     ▼
  ViewModel
     │
     ▼
  APIClient
     │
     ▼
    Model
```

```text
KOKOFriends/
├── Models/
├── Networking/
├── ViewModels/
├── Views/
└── ViewControllers/
```

- **Models** parse and validate API responses.
- **APIClient** handles network requests and JSON decoding.
- **ViewModel** owns merging, filtering, search, and demo-state logic.
- **ViewController** binds the ViewModel to UIKit components and handles user interaction.
- **Views** contain reusable presentation components.

## API Configuration

API endpoints are centralized in `KKAPIClient.m`, so the host or endpoint paths can be updated without editing each request method.

```text
man.json       User information
friend1.json   Friend data A
friend2.json   Friend data B
friend3.json   Friends with invitations
friend4.json   Empty state
```

## Requirements

- Xcode 26 or later
- iOS 16.6 or later

## Run

1. Clone or download the repository.
2. Open `KOKOFriends.xcodeproj`.
3. Select an iOS Simulator or device.
4. Build and run with `⌘R`.

