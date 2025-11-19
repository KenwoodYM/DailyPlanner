# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project Overview

**亲子时间规划师 (Daily Planner)** is an iOS family time management app built with SwiftUI and CoreData. It helps parents efficiently plan and manage after-work parent-child activities (16:30-24:00) using a drag-and-drop timeline interface.

## Essential Development Commands

### Building and Running
```bash
# Open project in Xcode
open DailyPlanner.xcodeproj

# Build and run (after opening in Xcode)
# Use Cmd+R in Xcode or select a simulator and click Run
```

### Testing
```bash
# Run unit tests
xcodebuild test -project DailyPlanner.xcodeproj -scheme DailyPlanner -destination 'platform=iOS Simulator,name=iPhone 15,OS=17.0'

# Run UI tests  
xcodebuild test -project DailyPlanner.xcodeproj -scheme DailyPlannerUITests -destination 'platform=iOS Simulator,name=iPhone 15,OS=17.0'

# Run specific test class
xcodebuild test -project DailyPlanner.xcodeproj -scheme DailyPlanner -destination 'platform=iOS Simulator,name=iPhone 15,OS=17.0' -only-testing:DailyPlannerTests/TestClassName

# Run single test method  
xcodebuild test -project DailyPlanner.xcodeproj -scheme DailyPlanner -destination 'platform=iOS Simulator,name=iPhone 15,OS=17.0' -only-testing:DailyPlannerTests/TestClassName/testMethodName
```

### Project Analysis
```bash
# View project structure
find DailyPlanner -name "*.swift" | head -20

# Search for specific functionality
grep -r "TimePlannerStore" DailyPlanner --include="*.swift"

# Find CoreData models
find . -name "*.xcdatamodeld"
```

## Core Architecture

### MVVM + Store Pattern
- **Views**: SwiftUI views handle UI rendering and user interaction
- **Store**: `TimePlannerStore` acts as single source of truth using `@Published` properties
- **Models**: CoreData entities (`ActivityPreset`, `ScheduledActivity`) with Swift extensions
- **Services**: Business logic modules for specific concerns

### Key Components

#### State Management
- `TimePlannerStore`: Central state manager using CoreData context
- Reactive updates via `@Published` properties and SwiftUI's observation system
- Single-directional data flow: View → Store → CoreData → View

#### Conflict Detection System
- `OverlapPolicy`: Complex algorithm limiting activity overlaps
- **Rules**: Max 2 concurrent activities, max 1 overlap cluster at a time
- **Strategy**: Strict mode initially, flexible mode after first conflict
- Uses scan-line algorithm for O(n log n) concurrency detection

#### Time Management
- **Time Window**: 16:30-24:00 (450 minutes total)
- **Granularity**: 5-minute snapping for all operations  
- **Coordinate System**: Minutes from 16:30 as origin (0-450 range)
- `DateHelper`: Utilities for local date handling and formatting

### Critical Business Logic

#### Activity Creation Workflow
1. Drag preset from sidebar to timeline
2. `TimePlannerStore.createFromPreset()` validates placement
3. `OverlapPolicy.validate()` checks conflict rules
4. CoreData entity created and saved
5. UI automatically updates via `@Published` properties

#### Drag & Drop System
- Custom `PresetTransfer`/`ActivityTransfer` models for data transfer
- Timeline position calculated via `AppConfig.minutes(fromY:)` 
- Automatic snapping to 5-minute grid
- Visual feedback with haptic responses

## File Structure Patterns

```
DailyPlanner/
├── App/                 # App entry point and bootstrap
├── Models/              # CoreData extensions and transfer models
├── Services/            # Business logic (conflict detection, config, helpers)
├── ViewModels/          # TimePlannerStore state management  
└── Views/               # SwiftUI views organized by feature
```

### Key Files to Understand
- `TimePlannerStore.swift`: Central state management and CoreData operations
- `OverlapPolicy.swift`: Complex conflict detection algorithm
- `AppConfig.swift`: Core constants and coordinate conversion utilities
- `TimePlannerRootView.swift`: Main app layout and navigation

## Development Guidelines

### CoreData Integration
- Always use provided `ModelContext` from environment
- All data operations go through `TimePlannerStore` methods
- Never direct CoreData access from Views
- Models use UUID-based identity for reliability

### State Management Rules  
- Views observe `TimePlannerStore` via `@ObservedObject`
- Store properties marked `@Published` for automatic UI updates
- Use `loadActivities()` and `loadPresets()` to refresh data after changes
- Validation happens in Store layer before CoreData operations

### Coordinate System
- Timeline uses minutes from 16:30 as coordinate system (0-450)
- Always use `AppConfig.snap()` for time alignment
- Convert between screen Y-coordinates and minutes via `AppConfig` utilities
- Validate bounds with `AppConfig.isWithinBounds()` before placement

### Drag & Drop Implementation
- Use `PresetTransfer`/`ActivityTransfer` for type-safe data transfer
- Handle drag state with notification cleanup in root view
- Implement both `.onDrag` and `.onDrop` modifiers appropriately
- Visual feedback through opacity and shadow changes

## Common Development Tasks

### Adding New Activity Properties
1. Update CoreData model in `DailyPlanner.xcdatamodeld`
2. Regenerate model classes if needed
3. Add validation in `ScheduledActivity.validateFields()`
4. Update creation logic in `TimePlannerStore.createFromPreset()`
5. Modify editor sheets for user input

### Extending Conflict Detection
1. Modify `OverlapPolicy.validate()` for new rules
2. Update `DenyReason` enum with new error cases
3. Add corresponding error messages
4. Test with `maxConcurrency()` and `clusters()` utility functions

### Timeline Layout Changes  
1. Update constants in `AppConfig`
2. Modify coordinate conversion functions
3. Test drag & drop positioning accuracy
4. Update visual scaling via `pointsPerMinute` ratio

## Platform Requirements

- **iOS 15.0+** minimum deployment target (支持 iPhone 6s)
- **SwiftUI** for all UI components (iOS 14+ 兼容)
- **CoreData** for local data persistence
- **iPhone and iPad** support with responsive layout
- **Portrait and Landscape** orientations supported
- **国际化支持**：简体中文、英语、日语、韩语

## iOS 15 兼容性

### 已处理的兼容性问题
- `Locale.current.languageCode` 替代了 iOS 16+ 的 API
- `@Environment(\.presentationMode)` 用于模态视图关闭
- `@available` 检查确保 `confirmationDialog` vs `actionSheet` 正确使用
- 所有 SwiftUI 组件都经过 iOS 15 兼容性验证

### 支持的设备范围
- iPhone 6s 及以后所有设备
- iPad (第6代) 及以后所有设备
- 覆盖约 95% 的活跃 iOS 设备
