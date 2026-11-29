# GalleryApp

## Project Overview

### Contacts

**Telegram:** https://t.me/Unity_one_love  
**Email:** sazanovichmaksim.dev@gmail.com

### Brief introduction

An iOS gallery application built with **Swift** and **UIKit**. It loads photos from the Unsplash API, supports pagination and full-screen swipe navigation, and saves favourite photos locally using Core Data.

### Additional Features (Beyond Requirements)

- **Shimmer Loading:** Custom `ShimmerView` skeleton placeholders during initial loading and image fetching.
- **Pull-to-Refresh:** Swipe down on the Gallery screen to reload the feed.
- **Context Menu (Long Press):** Peek & Pop photo preview with a quick action to add or remove from favourites.
- **User-Friendly Error Handling:** Separate user-facing alert messages (with Retry/Cancel) and technical debug descriptions.

### Solutions

- **Architecture:** MVVM + Coordinator
  - `AppCoordinator` and `ScreenFactory` manage navigation and dependency injection.
  - Reactive bindings powered by Combine.
- **Networking:** `URLSession` (`async/await`) with protocol-based `NetworkService` and `UnsplashService`.
- **Persistence:** Core Data (`CoreDataStack` + `FavouritesRepository`)
- **Image Loading & Caching:** Kingfisher.

## Screenshots

| Gallery | Detail | Favourites |
|:---:|:---:|:---:|
| ![Gallery](Media/Gallery.png) | ![Detail](Media/Detail.png) | ![Favourites](Media/Favourites.png) |

## Configuration & Setup

This project uses the **Unsplash API**. The API key is excluded from Git via `Secrets.xcconfig`.

### Prerequisites

- Xcode
- iOS 17.0+ deployment target
- Unsplash API Access Key

### Installation

1. Register or log in at [Unsplash Developers](https://unsplash.com/developers) and create an app to get an **Access Key**.

2. Clone the repository:

   ```bash
   git clone https://github.com/MaksimSazanovich/GalleryApp.git
   cd GalleryApp
   ```

3. Copy the example configuration file:

   ```bash
   cp GalleryApp/GalleryApp/App/Config/Secrets.xcconfig.example \
      GalleryApp/GalleryApp/App/Config/Secrets.xcconfig
   ```

4. Open `GalleryApp/GalleryApp/App/Config/Secrets.xcconfig` and replace `YOUR_ACCESS_KEY` with your Unsplash Access Key:

   ```text
   UNSPLASH_ACCESS_KEY = your_actual_access_key_here
   ```

5. Open `GalleryApp/GalleryApp.xcodeproj` in Xcode and wait for Swift Package Manager dependencies (SnapKit, Kingfisher) to resolve.

6. Run the application with **Cmd + R** or execute unit tests with **Cmd + U**.
