# `rebuild_heatmap`

Flutter uygulamalarında gereksiz widget yeniden çizimlerini (*rebuild*) hibrit olarak izleyen, ısı seviyesine (*heat level*) göre sınıflandıran ve geliştirici modunda canlı overlay rozetleri gösteren yerel performans analiz paketidir.

## Özellikler

- **Hibrit İzleme Mimarisi:**
  - `RebuildTracker`: Debug, profile ve release derlemelerinde deterministik olarak çalışan açık (*explicit*) widget takipçisi.
  - `AutoRebuildTreeHook`: Yalnızca debug/profile derlemelerinde ve `HeatmapMode.inspector` modunda `debugOnRebuildDirtyWidget` kancasını zincirleyerek ağaç genelindeki rebuild'leri otomatik yakalar (önceki callback'i korur ve `detach()` sırasında geri yükler).
- **Çift Çalışma Modu (`HeatmapMode`):**
  - `HeatmapMode.inspector`: Canlı overlay rozetleri, throttle'lı güncelleme ve isteğe bağlı otomatik ağaç kancası aktif olur.
  - `HeatmapMode.silentProduction`: Sıfır `OverlayEntry`, sıfır layout okuması; yalnızca `<1ms` sessiz sayaç takibi yapar.
- **Özelleştirilebilir Eşik Değerleri:** `HeatmapThresholds` ile `warm`, `hot` ve `critical` rebuild eşiklerini ve zaman penceresini (`windowMs`) yapılandırabilirsiniz.
- **Güvenli Overlay Katmanı:** `HeatmapOverlayController` ve `HeatmapOverlayLayer` dokunmaları engellemez (`IgnorePointer`), `SafeArea` sınırlarına sabitlenir ve kendi widget'larını `HeatmapOverlayMarker` ile O(1) sürede filtreleyerek sonsuz rebuild döngüsünü önler.
- **Dışa Aktarma (Export):** `HeatmapJsonExporter` ile yapılandırılmış JSON, `HeatmapConsoleExporter` ile en çok yeniden çizilen widget'ları sıralayan konsol raporu üretir.
- **Clean Architecture Uyumu:** `domain`, `data` ve `presentation` katmanları birbirinden izoledir.

## Gereksinimler

- Dart SDK: `^3.12.0`
- Flutter: `>=3.24.0`

## Kurulum

Bu paket proje içi yerel paket (`publish_to: none`) olarak yapılandırılmıştır. Kullanmak istediğiniz Flutter uygulamasının `pubspec.yaml` dosyasına `path` bağımlılığı olarak ekleyin:

```yaml
dependencies:
  flutter:
    sdk: flutter
  rebuild_heatmap:
    path: packages/rebuild_heatmap
```

Ardından bağımlılıkları yükleyin:

```bash
flutter pub get
```

## Kullanım

### 1. Repository, Overlay Controller ve Tree Hook Kurulumu

```dart
import 'package:flutter/widgets.dart';
import 'package:rebuild_heatmap/rebuild_heatmap.dart';

// 1. Repository oluşturun
final heatmapRepository = InMemoryRebuildHeatmapRepository(
  initialMode: HeatmapMode.inspector,
  evaluator: const EvaluateHeatLevelUseCase(
    thresholds: HeatmapThresholds(
      warmCount: 5,
      hotCount: 15,
      criticalCount: 30,
      windowMs: 5000,
    ),
  ),
);

// 2. Overlay etiketlerini (l10n üzerinden) ve controller'ı oluşturun
final overlayController = HeatmapOverlayController(
  repository: heatmapRepository,
  labels: HeatmapLabels(
    heatLevelLabelBuilder: (level) => level.name,
    semanticsLabelBuilder: (widgetName, count, level) =>
        '$widgetName $count kez yeniden çizildi (${level.name})',
  ),
  tokens: const HeatmapTokens.light(),
);

// 3. İsteğe bağlı otomatik ağaç kancasını oluşturun
final autoTreeHook = AutoRebuildTreeHook(repository: heatmapRepository);
```

### 2. Overlay'i Uygulama Ekranına Bağlama

`Overlay.of(context)` erişilebilir olduğunda (örneğin `initState` sonrası ilk karede) `overlayController.attach(overlayState)` çağrısını yapın:

```dart
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay != null) {
      overlayController.attach(overlay);
    }
  });
}
```

### 3. Kritik Widget'ları `RebuildTracker` ile Sarma

`RebuildTracker`, sarılan widget her `build` olduğunda sayacı artırır ve `inspector` modunda rozet konumunu (`Rect`) otomatik günceller:

```dart
RebuildTracker(
  widgetKey: 'product_price_card',
  widgetName: 'ProductPriceCard',
  repository: heatmapRepository,
  overlayController: overlayController,
  child: ProductPriceCard(price: price),
)
```

### 4. Çalışma Modu ve Otomatik Kancayı Yönetme

Üretim (veya sessiz ölçüm) moduna geçerken overlay ve ağaç kancasını tek noktadan senkronize edebilirsiniz:

```dart
void setInspectorMode(bool enabled) {
  final mode = enabled ? HeatmapMode.inspector : HeatmapMode.silentProduction;
  heatmapRepository.setMode(mode);
  overlayController.syncMode(mode);
  autoTreeHook.sync(enabled: enabled, mode: mode);
}
```

### 5. Raporu Dinleme ve Dışa Aktarma

Anlık metrikleri `heatmapRepository.getSnapshot()` ile alabilir veya `heatmapRepository.watchSnapshot()` stream'ini dinleyebilirsiniz.

JSON veya konsol raporu üretmek için `ExportHeatmapReportUseCase` kullanın:

```dart
final exportUseCase = ExportHeatmapReportUseCase(
  repository: heatmapRepository,
  formatter: const HeatmapConsoleExporter(),
);

// JSON çıktısı
final jsonReport = exportUseCase.exportJson();

// Konsol çıktısı (en çok rebuild olanlara göre sıralı)
final consoleReport = exportUseCase.exportConsole(
  labels: HeatmapReportLabels(
    reportTitle: 'Rebuild Heatmap Raporu',
    modeLabel: 'Mod',
    totalRebuildsLabel: 'Toplam Rebuild',
    trackedWidgetsLabel: 'İzlenen Widget',
    emptyLabel: 'Kayıtlı rebuild bulunmuyor.',
    modeNameBuilder: (mode) => mode.name,
    heatLevelNameBuilder: (level) => level.name,
    sourceNameBuilder: (source) => source.name,
    truncatedNoticeBuilder: (count) => '$count widget bellek sınırı nedeniyle kırpıldı.',
  ),
);
```

## Mimari Yapı

```text
lib/
├── rebuild_heatmap.dart            # Public API barrel dosyası
└── src/
    ├── domain/                     # Saf Dart katmanı (Flutter bağımlılığı yok)
    │   ├── constants/              # HeatmapLimits
    │   ├── entities/               # HeatLevel, HeatmapMode, HeatmapSnapshot, HeatmapThresholds, ...
    │   ├── repositories/           # RebuildHeatmapRepository
    │   └── usecases/               # EvaluateHeatLevelUseCase, ExportHeatmapReportUseCase
    ├── data/                       # Depolama ve dışa aktarım katmanı
    │   ├── exporters/              # HeatmapJsonExporter, HeatmapConsoleExporter
    │   └── repositories/           # InMemoryRebuildHeatmapRepository
    └── presentation/               # Flutter takip ve overlay katmanı
        ├── overlay/                # HeatmapOverlayController, HeatmapOverlayLayer, HeatmapBadge, ...
        ├── tokens/                 # HeatmapTokens
        └── tracking/               # RebuildTracker, AutoRebuildTreeHook
```

## Yaşam Döngüsü ve Dikkat Edilmesi Gerekenler

- Uygulama veya ekran kapanırken `autoTreeHook.dispose()`, `overlayController.dispose()` ve `heatmapRepository.dispose()` çağrılarını mutlaka yapın.
- Başka bir sekmeye veya ekrana geçildiğinde overlay rozetlerini geçici olarak gizlemek için `overlayController.setHostVisible(false)` kullanabilirsiniz.
- Rozet ve rapor metinleri için sabit metin yerine `HeatmapLabels` ve `HeatmapReportLabels` üzerinden uygulamanızın `l10n` çevirilerini sağlayın.
