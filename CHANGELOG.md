# Changelog
All notable changes to this project will be documented in this file.

## [3.1.0](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/3.1.0)
Released on 2026-12-29.
### Added
- Offline packs are stored in Library/Application Support, so they aren't backed up to iCloud or deleted when space is low.
- SDK logs hide the API key and the key/mtsid URL values, including logs sent to custom loggers.

### Fixed
- Offline satellite and terrain tiles are saved with their real format, so they load. 
- A pack is no longer marked failed after every resource downloaded, including when resuming a complete pack.
- Map, style and gesture calls no longer crash after the map view is freed; they return bridgeNotLoaded.
- Fixed a retain cycle in MTCustomAnnotationView.

## [3.0.0](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/3.0.0)
Released on 2026-12-01.
### Added
- Location tracking API is now a separate product within the package.

## [2.5.0](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/2.5.0)
Released on 2026-11-23.
### Added
- Map navigation methods now contain experimental tile preloading feature.
### Fixed
- Attributions are now being fully sanitazed.

## [2.4.0](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/2.4.0)
Released on 2026-11-06.
### Added
- New `MTLayerQuery` class introduced allowing simple layer querying and legend creation.

## [2.3.1](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/2.3.1)
Released on 2026-11-03.
### Fixed
- The `getMapTilerSessionID` now returns proper type.
- MTMapView `commonInit` duplicate is removed.

## [2.3.0](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/2.3.0)
Released on 2026-10-30.
### Added
- Estimation API now calcuates with improved accurracy using calibrated snapshots.
- Default Offline Pack Glyph ranges are changed to .latinGreekCyrillic and new .all case is added.

## [2.2.0](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/2.2.0)
Released on 2026-10-27.
### Added
- Users now have option to set EU endpoint for the API in addition to the default one.

## [2.1.3](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/2.1.3)
Released on 2026-08-24.
### Fixed
- Offline pack retry mechanism updated to accomodate 429s.

## [2.1.2](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/2.1.2)
Released on 2026-08-12.
### Added
- Missing bridge mechanism for custom layer support.

## [2.1.1](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/2.1.1)
Released on 2026-08-03.
### Fixed
- Leak in script handler is sanitized.
- Destroy method created.

## [2.1.0](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/2.1.0)
Released on 2026-07-23.
### Added
- Option to set application identifier.
- Feature querying.

## [2.0.0](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/2.0.0)
Released on 2026-06-05.
### Added
- New MTOfflinePack API providing options for map region downloads for the offline usage. Download and serve map regions while not connected to the internet. Supports all the base styles and glyph ranges.
- Replaced Basic style with Base style.
- Added new v4 base map styles.

## [1.3.2](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/1.3.2)
Released on 2026-03-26.
### Fixed
- MTVectorHelpers now properly remove source and layers.

## [1.3.1](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/1.3.1)
Released on 2026-03-06.
### Fixed
- MacOS via Catalyst double zoom to drag gesture now properly handles the drag event.

## [1.3.0](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/1.3.0)
Released on 2026-02-27.
### Added
- Polygon, Polyline and Heatmap helpers: Simple way to add data to the map
- New layers: Hillside, Fill Extrusion and Heatmap
- New sources: Raster DEM, Image and Video
- New performance presets added for more robust settings customization

## [1.2.1](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/1.2.1)
Released on 2026-01-23.
### Fixed
Bridging performance regression introduced in iOS 26.2 patched.

## [1.2.0](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/1.2.0)
Released on 2025-12-12.
### Added
- Raster source: Custom raster and raster DEM data can now be added to the map.
- Raster layer: New raster layer allows visualization of custom raster data.
- MTCircle layer: Added new type of layer for visualizing data as circles.
- Clustering filters: MTCircle and MTSymbol layers now support clustering filters and expressions.

## [1.1.0](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/1.1.0)
Released on 2025-10-14.
### Added
- Space: The space option allows customizing the background environment of the globe, simulating deep space or skybox effects.
- Halo: The halo option adds a gradient-based atmospheric glow around the globe, simulating the visual effect of Earth's atmosphere when viewed from space.
### Fixed
- Xcode 26 build issues pertaining to MTInternalLogger class mitigated.

## [1.0.2](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/1.0.2)
Released on 2025-07-22.
### Fixed
- Bug with using `.ignoreSafeArea()` on `MTMapViewContainer` is now fixed and layout is properly propagated.

## [1.0.1](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/1.0.1)
Released on 2025-06-05.
### Fixed
- Potential bug with MTSource and MTLayer insertion before style is loaded is now fixed.

## [1.0.0](https://github.com/maptiler/maptiler-sdk-swift/releases/tag/1.0.0)
Released on 2025-05-14.
### Added
- Initial public release
