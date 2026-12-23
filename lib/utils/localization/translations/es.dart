import '../locale_keys.dart';

class EsTranslations {
  EsTranslations._();

  static const Map<String, String> translations = {
    // Común
    LocaleKeys.success: 'Éxito',
    LocaleKeys.error: 'Error',
    LocaleKeys.info: 'Información',
    LocaleKeys.warning: 'Advertencia',
    LocaleKeys.close: 'Cerrar',
    LocaleKeys.cancel: 'Cancelar',
    LocaleKeys.confirm: 'Confirmar',
    LocaleKeys.delete: 'Eliminar',
    LocaleKeys.clearAll: 'Borrar todo',
    LocaleKeys.copied: 'Copiado',
    LocaleKeys.copiedToClipboard: '%s copiado al portapapeles',
    LocaleKeys.noVideoPlaying: 'No hay ningún vídeo reproduciéndose',
    LocaleKeys.noSegmentsToClear: 'No hay segmentos que borrar',

    // Menú
    LocaleKeys.menuOpenFile: 'Abrir archivo',
    LocaleKeys.menuAlbumFavorites: 'Álbum/Favoritos',
    LocaleKeys.menuAddCurrentItemToFavorites:
        'Añadir elemento actual a favoritos',
    LocaleKeys.menuAddCurrentFolderToFavorites:
        'Añadir carpeta actual a favoritos',
    LocaleKeys.menuEditFavorites: 'Editar favoritos',
    LocaleKeys.menuTools: 'Herramientas',
    LocaleKeys.menuBrowserWindow: 'Ventana del navegador',
    LocaleKeys.menuCaptureFullScreen: 'Capturar pantalla completa',
    LocaleKeys.menuCaptureArea1: 'Capturar área 1',
    LocaleKeys.menuCaptureArea2: 'Capturar área 2',
    LocaleKeys.menuScreenCaptureSettings: 'Configuración de captura',
    LocaleKeys.menuOpenUrl: 'Abrir URL',
    LocaleKeys.menuOpenFolder: 'Abrir carpeta',
    LocaleKeys.menuOpenClipboard: 'Abrir archivos/URL del portapapeles',
    LocaleKeys.menuLoadExternalAudio: 'Cargar audio externo',
    LocaleKeys.menuReopenCurrentItem: 'Reabrir elemento actual/último',
    LocaleKeys.menuClosePlayback: 'Cerrar reproducción',
    LocaleKeys.menuPlayback: 'Reproducción',
    LocaleKeys.menuPreviousItem: 'Elemento anterior',
    LocaleKeys.menuNextItem: 'Elemento siguiente',
    LocaleKeys.menuChapterBookmark: 'Capítulo/Marcador',
    LocaleKeys.menuPreviousChapter: 'Capítulo anterior',
    LocaleKeys.menuNextChapter: 'Capítulo siguiente',
    LocaleKeys.menuJumpToTime: 'Saltar a tiempo...',
    LocaleKeys.menuJumpToStart: 'Punto inicial',
    LocaleKeys.menuJumpToMiddle: 'Punto medio',
    LocaleKeys.menuJumpNearEnd: '30 segundos antes del final',
    LocaleKeys.menuSpeedDown: 'Reducir velocidad',
    LocaleKeys.menuSpeedUp: 'Aumentar velocidad',
    LocaleKeys.menuSpeed: 'Velocidad',
    LocaleKeys.menuNormalSpeed: 'Velocidad normal (1,0x)',
    LocaleKeys.menuRepeatPlayback: 'Repetir reproducción',
    LocaleKeys.menuRepeatDisabled: 'Desactivar repetición',
    LocaleKeys.menuRepeatPlaylist: 'Repetir lista',
    LocaleKeys.menuRepeatItem: 'Repetir elemento actual',
    LocaleKeys.menuShufflePlayback: 'Usar reproducción aleatoria',
    LocaleKeys.menuPlaybackSettings: 'Ajustes de reproducción...',
    LocaleKeys.menuPlaybackSpeedStep: 'Incremento de velocidad',
    LocaleKeys.menuKeepPlaybackSpeedChanges: 'Mantener cambios de velocidad',
    LocaleKeys.menuShowThumbnailPreview: 'Mostrar vista previa al buscar',
    LocaleKeys.menuShowSeekTime: 'Mostrar tiempo de búsqueda',
    LocaleKeys.menuShowBookmarkMarkers: 'Mostrar marcadores de capítulos',
    LocaleKeys.menuPauseWhenSeeking: 'Pausar al buscar con el ratón',
    LocaleKeys.menuHideCursorFullscreen: 'Ocultar cursor en pantalla completa',
    LocaleKeys.playbackUnavailableFeatures:
        'Funciones de reproducción no disponibles',
    LocaleKeys.playbackUnavailableFeaturesInfo:
        'Backend seleccionado: %s. Estas funciones no están disponibles en esta versión.',
    LocaleKeys.playbackChapterNavigationUnavailable:
        'Capítulos/escenas: no todos los backends exponen los datos de capítulos.',
    LocaleKeys.playbackSeamlessUnavailable:
        'Reproducción continua: la API compartida no puede precargar el siguiente elemento.',
    LocaleKeys.playbackTimeStretchUnavailable:
        'Algoritmos de estiramiento de audio: la selección depende del backend.',
    LocaleKeys.playbackScreenSaverUnavailable:
        'Evitar el salvapantallas: depende de la sesión de escritorio de Linux.',
    LocaleKeys.playbackWindowControlsUnavailable:
        'Posición de ventana/prioridad: el escritorio las controla o restringe.',
    LocaleKeys.menuWindowSize: 'Tamaño de ventana',
    LocaleKeys.menuMinimize: 'Minimizar',
    LocaleKeys.menuMaximizeRestore: 'Maximizar/Restaurar',
    LocaleKeys.menuFullscreen: 'Pantalla completa',
    LocaleKeys.menuExitFullscreen: 'Salir de pantalla completa',
    LocaleKeys.menuControlPanel: 'Panel de control',
    LocaleKeys.menuPlaybackSystemInfo: 'Reproducción/Información del sistema',
    LocaleKeys.menuSubtitles: 'Subtítulos',
    LocaleKeys.menuAddSubtitle: 'Añadir subtítulos',
    LocaleKeys.menuDisableSubtitle: 'Desactivar subtítulos',
    LocaleKeys.menuShowHideSubtitles: 'Mostrar/Ocultar subtítulos',
    LocaleKeys.menuSubtitleSync: 'Ajustar sincronización',
    LocaleKeys.menuSubtitleSettings: 'Ajustes de subtítulos',
    LocaleKeys.menuSaveSubtitleAsVideo: 'Guardar con el nombre del vídeo',
    LocaleKeys.menuSaveSubtitleAs: 'Guardar subtítulos como...',
    LocaleKeys.menuSubtitleLimits: 'Disponibilidad de funciones de subtítulos',
    LocaleKeys.menuAudio: 'Audio',
    LocaleKeys.menuPreferences: 'Preferencias',
    LocaleKeys.menuKeyboardBindings: 'Atajos de teclado',
    LocaleKeys.menuDoubleClickAction: 'Acción al doble clic',
    LocaleKeys.menuMaximizeMinimizeWindow: 'Maximizar/Minimizar ventana',
    LocaleKeys.menuPlayPauseVideo: 'Reproducir/Pausar vídeo',
    LocaleKeys.menuSeekIntervals: 'Intervalos de avance',
    LocaleKeys.menuWhenPlaylistEnds: 'Cuando termine la lista de reproducción',
    LocaleKeys.menuShowHomeScreen: 'Mostrar pantalla de inicio',
    LocaleKeys.menuShutdownApplication: 'Cerrar la aplicación',
    LocaleKeys.menuLanguage: 'Idioma',
    LocaleKeys.menuPlaybackBackend: 'Backend de reproducción',
    LocaleKeys.menuPlaylist: 'Lista de reproducción',
    LocaleKeys.menuPlaylistType: 'Tipo de lista',
    LocaleKeys.menuDefault: 'Predeterminado',
    LocaleKeys.menuPotPlayer: 'Pot Player',
    LocaleKeys.menuShufflePlaylist: 'Reproducción aleatoria',
    LocaleKeys.menuWhenLoadingFiles: 'Al cargar archivos',
    LocaleKeys.menuClearAndReplacePlaylist: 'Borrar y reemplazar la lista',
    LocaleKeys.menuAppendToExistingPlaylist: 'Añadir a la lista existente',
    LocaleKeys.menuBookmarks: 'Marcadores',
    LocaleKeys.menuAddBookmark: 'Añadir marcador',
    LocaleKeys.menuShowBookmarks: 'Mostrar marcadores',
    LocaleKeys.menuNextBookmark: 'Marcador siguiente',
    LocaleKeys.menuPreviousBookmark: 'Marcador anterior',
    LocaleKeys.menuClearAllBookmarks: 'Borrar todos los marcadores',
    LocaleKeys.menuAbLoopSegments: 'Segmentos de bucle A-B',
    LocaleKeys.menuAddSegmentAtCurrentPosition:
        'Añadir segmento en la posición actual',
    LocaleKeys.menuShowSegments: 'Mostrar segmentos',
    LocaleKeys.menuStartStopABLoopPlayback: 'Iniciar/Detener el bucle A-B',
    LocaleKeys.menuNextSegment: 'Segmento siguiente',
    LocaleKeys.menuPreviousSegment: 'Segmento anterior',
    LocaleKeys.menuImportPBF: 'Importar archivo PBF...',
    LocaleKeys.menuExportPBF: 'Exportar a archivo PBF...',
    LocaleKeys.menuClearAllSegments: 'Borrar todos los segmentos',
    LocaleKeys.menuAbout: 'Acerca de',
    LocaleKeys.menuExit: 'Salir',
    LocaleKeys.menuNoAdditionalTracks:
        'No hay pistas de audio adicionales disponibles',

    // Diálogos
    LocaleKeys.dialogClearAllBookmarksTitle: '¿Borrar todos los marcadores?',
    LocaleKeys.dialogClearAllBookmarksMessage:
        'Esto eliminará todos los marcadores de este vídeo. Esta acción no se puede deshacer.',
    LocaleKeys.dialogClearAllSegmentsTitle: '¿Borrar todos los segmentos?',
    LocaleKeys.dialogClearAllSegmentsMessage:
        'Esto eliminará todos los segmentos de bucle A-B de este vídeo. Esta acción no se puede deshacer.',
    LocaleKeys.dialogDeleteFileTitle: 'Eliminar archivo',
    LocaleKeys.dialogMoveToTrashTitle: 'Mover a la papelera',
    LocaleKeys.dialogMoveToTrashMessage:
        '¿Mover "%s" a la papelera? Podrás restaurarlo desde allí.',
    LocaleKeys.dialogDeleteFileMessage:
        '¿Seguro que desea eliminar permanentemente «%s» del disco?',
    LocaleKeys.dialogJumpToTimeTitle: 'Saltar a tiempo',
    LocaleKeys.dialogJumpToTimeHint: 'Introduce segundos, MM:SS o HH:MM:SS.mmm',
    LocaleKeys.dialogInvalidJumpTime:
        'Introduce un tiempo válido dentro de la duración del medio',

    // Notificaciones
    LocaleKeys.snackPlaylistShuffled: 'Lista de reproducción aleatoria',
    LocaleKeys.snackPlaylistShuffledMsg:
        'El orden de la lista se ha aleatorizado',
    LocaleKeys.snackPlaylistEndBehaviorUpdated:
        'Comportamiento al final de la lista actualizado',
    LocaleKeys.snackPlaylistEndHomeMsg:
        'Mostrará la pantalla de inicio cuando termine la lista',
    LocaleKeys.snackPlaylistEndShutdownMsg:
        'Cerrará la aplicación cuando termine la lista',
    LocaleKeys.snackPlaylistBehaviorUpdated:
        'Comportamiento de la lista actualizado',
    LocaleKeys.snackPlaylistLoadClearMsg:
        'Los archivos nuevos borrarán la lista',
    LocaleKeys.snackPlaylistLoadAppendMsg:
        'Los archivos nuevos se añadirán a la lista',
    LocaleKeys.snackBookmarkAdded: 'Marcador añadido',
    LocaleKeys.snackBookmarkAddedMsg: 'Marcador guardado en %s',
    LocaleKeys.snackFailedAddBookmark: 'Error al añadir el marcador',
    LocaleKeys.snackBookmarkExists: 'Ya existe un marcador en %s',
    LocaleKeys.snackBookmarkDeleted: 'Marcador eliminado',
    LocaleKeys.snackBookmarkDeletedMsg: 'Marcador eliminado en %s',
    LocaleKeys.snackFailedDeleteBookmark: 'Error al eliminar el marcador',
    LocaleKeys.snackFailedUpdateBookmarkName:
        'Error al actualizar el nombre del marcador',
    LocaleKeys.snackNoBookmarksAvailable:
        'No hay marcadores disponibles. Pulse Ctrl+B para añadir uno.',
    LocaleKeys.snackJumpedFirstBookmark: 'Saltado al primer marcador: %s',
    LocaleKeys.snackJumpedBookmark: 'Saltado al marcador: %s',
    LocaleKeys.snackJumpedLastBookmark: 'Saltado al último marcador: %s',
    LocaleKeys.snackJumpedToTime: 'Saltado a: %s',
    LocaleKeys.snackBookmarksCleared: 'Marcadores borrados',
    LocaleKeys.snackBookmarksClearedMsg:
        'Se han eliminado todos los marcadores de este vídeo',
    LocaleKeys.snackFailedClearBookmarks: 'Error al borrar los marcadores',
    LocaleKeys.snackABLoopsLoaded: 'Bucles A-B cargados',
    LocaleKeys.snackSegmentsLoadedFrom:
        '%1\$d segmento(s) cargado(s) desde %2\$s',
    LocaleKeys.snackFailedLoadPBF: 'Error al cargar el archivo PBF: %s',
    LocaleKeys.snackSegmentAdded: 'Segmento añadido',
    LocaleKeys.snackSegmentAddedMsg: 'Segmento de bucle A-B añadido en %s',
    LocaleKeys.snackFailedAddSegment: 'Error al añadir el segmento',
    LocaleKeys.snackUnableGetPosition: 'No se puede obtener la posición actual',
    LocaleKeys.snackSegmentUpdated: 'Segmento actualizado',
    LocaleKeys.snackFailedUpdateSegment: 'Error al actualizar el segmento',
    LocaleKeys.snackSegmentDeleted: 'Segmento eliminado',
    LocaleKeys.snackSegmentDeletedMsg: 'Segmento eliminado en %s',
    LocaleKeys.snackFailedDeleteSegment: 'Error al eliminar el segmento',
    LocaleKeys.snackSegmentsCleared: 'Segmentos borrados',
    LocaleKeys.snackSegmentsClearedMsg:
        'Se han eliminado todos los segmentos de bucle A-B',
    LocaleKeys.snackFailedClearSegments: 'Error al borrar los segmentos',
    LocaleKeys.snackImportSuccessful: 'Importación correcta',
    LocaleKeys.snackImportSuccessfulMsg:
        '%1\$d segmento(s) importado(s) desde el archivo PBF',
    LocaleKeys.snackFailedImportPBF: 'Error al importar el archivo PBF: %s',
    LocaleKeys.snackNoSegmentsToExport: 'No hay segmentos para exportar',
    LocaleKeys.snackExportABLoopsTitle: 'Exportar bucles A-B',
    LocaleKeys.snackExportSuccessful: 'Exportación correcta',
    LocaleKeys.snackExportSuccessfulMsg: 'Bucles A-B exportados a %s',
    LocaleKeys.snackFailedExportPBF: 'Error al exportar el archivo PBF: %s',
    LocaleKeys.snackNoABLoopSegments:
        'No hay segmentos de bucle A-B disponibles',
    LocaleKeys.snackABLoopStarted:
        'Reproducción en bucle A-B iniciada (%1\$d segmento(s))',
    LocaleKeys.snackABLoopStopped: 'Reproducción en bucle A-B detenida',
    LocaleKeys.snackNoSegments: 'No hay segmentos disponibles',
    LocaleKeys.snackJumpedToSegment: 'Saltado al segmento %d',
    LocaleKeys.snackAudioTrackChanged: 'Pista de audio cambiada',
    LocaleKeys.snackAudioTrackChangedMsg: 'Cambiado a %s',
    LocaleKeys.snackFailedSwitchAudioTrack:
        'Error al cambiar la pista de audio: %s',
    LocaleKeys.snackSubtitleLoaded: 'Subtítulos cargados',
    LocaleKeys.snackSubtitleLoadedMsg:
        'Archivo de subtítulos cargado correctamente',
    LocaleKeys.snackSubtitleFormatError:
        'Solo se admiten los formatos SRT, VTT, ASS y SSA',
    LocaleKeys.snackFillAllFields: 'Rellene todos los campos',
    LocaleKeys.snackAlreadyAdded: 'Ya añadido',
    LocaleKeys.snackAlreadyAddedMsg:
        'Este álbum ya está en su lista de reproducción',
    LocaleKeys.snackPlaylistCreated: 'Lista de reproducción creada',
    LocaleKeys.snackPlaylistCreatedMsg:
        'La nueva lista de reproducción se ha añadido correctamente',
    LocaleKeys.snackFailedDeleteFile: 'Error al eliminar el archivo',
    LocaleKeys.snackDeleted: 'Eliminado',
    LocaleKeys.snackDeletedAndSkipped:
        'Archivo eliminado y saltado al siguiente',
    LocaleKeys.snackDeletedSuccessfully: 'Archivo eliminado correctamente',
    LocaleKeys.snackFailedMoveToTrash:
        'No se pudo mover el archivo a la papelera',
    LocaleKeys.snackNoChapters:
        'No hay capítulos disponibles para este elemento',
    LocaleKeys.snackMovedToTrash: 'Archivo movido a la papelera',
    LocaleKeys.snackMovedToTrashAndSkipped:
        'Archivo movido a la papelera y se pasó al siguiente',
    LocaleKeys.snackKeyBindingUpdated: 'Atajo de teclado actualizado',
    LocaleKeys.snackSwappedKeys: 'Teclas intercambiadas para «%1\$s» y «%2\$s»',
    LocaleKeys.snackKeyAssignedTo: '%1\$s ahora está asignado a %2\$s',
    LocaleKeys.snackResetComplete: 'Restablecimiento completado',
    LocaleKeys.snackResetCompleteMsg:
        'Los atajos de teclado se han restablecido a los valores predeterminados',
    LocaleKeys.snackErrorLaunchingUrl: 'Error al abrir la URL: %s',

    // Ajustes de avance
    LocaleKeys.seekTitle: 'Ajustes de intervalos de avance',
    LocaleKeys.seekResetMsg:
        'Ajustes de avance restablecidos a los valores predeterminados',
    LocaleKeys.seekResetToDefaults: 'Restablecer valores predeterminados',
    LocaleKeys.seekSeekMode: 'Modo de avance',
    LocaleKeys.seekRegularSeek: 'Avance normal',
    LocaleKeys.seekBigSeek: 'Avance grande',
    LocaleKeys.seekAdaptive: 'Adaptativo (según porcentaje)',
    LocaleKeys.seekAdaptiveDesc:
        'Avanza según la duración del vídeo (p. ej., 1 % o 5 %)',
    LocaleKeys.seekFixed: 'Fijo (según segundos)',
    LocaleKeys.seekFixedDesc:
        'Avanza un número fijo de segundos (p. ej., 5 s o 30 s)',
    LocaleKeys.seekRangePercentSmall: 'Rango: 0,5 % - 10 %',
    LocaleKeys.seekRangePercentBig: 'Rango: 1 % - 20 %',
    LocaleKeys.seekRangeSeconds: 'Rango: %1\$d - %2\$d s',

    // Ajustes de subtítulos
    LocaleKeys.subtitleTitle: 'Ajustes de subtítulos',
    LocaleKeys.subtitleTabFont: 'Fuente',
    LocaleKeys.subtitleTabPosition: 'Posición',
    LocaleKeys.subtitleTabAdvanced: 'Avanzado',
    LocaleKeys.subtitleResetToDefaults: 'Restablecer valores predeterminados',
    LocaleKeys.subtitleResetMsg:
        'Ajustes de subtítulos restablecidos a los valores predeterminados',
    LocaleKeys.subtitleFont: 'Fuente',
    LocaleKeys.subtitleSize: 'Tamaño',
    LocaleKeys.subtitlePreview: 'Vista previa',
    LocaleKeys.subtitleSampleText: 'Texto de muestra de subtítulos',
    LocaleKeys.subtitleUp: 'Arriba',
    LocaleKeys.subtitleDown: 'Abajo',
    LocaleKeys.subtitleLeft: 'Izquierda',
    LocaleKeys.subtitleRight: 'Derecha',
    LocaleKeys.subtitleVerticalHorizontal:
        'Vertical: %1\$spx  |  Horizontal: %2\$spx',
    LocaleKeys.subtitleTextAlignment: 'Alineación del texto',
    LocaleKeys.subtitleTextColor: 'Color del texto',
    LocaleKeys.subtitleText: 'Texto',
    LocaleKeys.subtitleBackgroundColor: 'Color de fondo',
    LocaleKeys.subtitleBackground: 'Fondo',
    LocaleKeys.subtitleOutlineWidth: 'Grosor del contorno',
    LocaleKeys.subtitlePickColor: 'Elegir color de %1\$s',
    LocaleKeys.subtitleSelectColor: 'Seleccionar color',
    LocaleKeys.subtitleSelectColorShade: 'Seleccionar tono de color',
    LocaleKeys.subtitleDone: 'Listo',
    LocaleKeys.subtitleSyncTitle: 'Sincronización de subtítulos',
    LocaleKeys.subtitleSyncCurrent: 'Retraso: %1\$s s',
    LocaleKeys.subtitleSyncReset: 'Restablecer',
    LocaleKeys.subtitleBackendUnavailable:
        'Las pistas de subtítulos solo están disponibles con el backend mpv. GStreamer y VLC no exponen sus pistas a la aplicación.',
    LocaleKeys.subtitleUnsupportedFeatures:
        'No implementado: búsqueda/descarga en línea, traducción en línea, reconocimiento de voz Whisper, renderizado 3D/TV-Out/VMR/EVR y procesamiento avanzado.',
    LocaleKeys.subtitleMissingFile:
        'El archivo de subtítulos guardado ya no existe.',
    LocaleKeys.subtitleFilePathUnavailable:
        'El archivo seleccionado no tiene una ruta local legible.',
    LocaleKeys.subtitleLocalVideoRequired:
        'Se necesita un vídeo local para guardar con su nombre.',
    LocaleKeys.subtitleNoFileToSave:
        'Carga primero un archivo de subtítulos externo.',
    LocaleKeys.subtitleSaved: 'Subtítulos guardados',
    LocaleKeys.subtitleSavedMsg:
        'El archivo de subtítulos se guardó correctamente.',

    // Atajos de teclado
    LocaleKeys.keyboardLoading: 'Cargando preferencias de teclado...',
    LocaleKeys.keyboardTitle: 'Atajos de teclado',
    LocaleKeys.keyboardEnabled: 'Activado',
    LocaleKeys.keyboardDisabled: 'Desactivado',
    LocaleKeys.keyboardInstruction:
        'Haga clic en un atajo para cambiarlo y pulse la nueva tecla que desea asignar.',
    LocaleKeys.keyboardDisabledWarning:
        'Los atajos de teclado están desactivados. Use el interruptor superior para activarlos.',
    LocaleKeys.keyboardPressAnyKey: 'Pulse cualquier tecla...',
    LocaleKeys.keyboardUnassigned: 'Sin asignar',
    LocaleKeys.keyboardHoldCtrlShift: 'Mantener Ctrl + Mayús + tecla',
    LocaleKeys.keyboardHoldShift: 'Mantener Mayús + tecla',
    LocaleKeys.keyboardHoldCtrl: 'Mantener Ctrl + tecla',
    LocaleKeys.keyboardPressKeyFor: 'Pulse una tecla para',
    LocaleKeys.kbdPlayPause: 'Reproducir/Pausar',
    LocaleKeys.kbdEnterFullscreen: 'Entrar en pantalla completa',
    LocaleKeys.kbdToggleMaximize: 'Maximizar ventana',
    LocaleKeys.kbdSeekBackward: 'Avanzar hacia atrás',
    LocaleKeys.kbdSeekForward: 'Avanzar hacia delante',
    LocaleKeys.kbdBigSeekBackward: 'Avance grande hacia atrás',
    LocaleKeys.kbdBigSeekForward: 'Avance grande hacia delante',
    LocaleKeys.kbdVolumeUp: 'Subir volumen',
    LocaleKeys.kbdVolumeDown: 'Bajar volumen',
    LocaleKeys.kbdToggleMute: 'Silenciar',
    LocaleKeys.kbdToggleSubtitles: 'Activar/desactivar subtítulos',
    LocaleKeys.kbdExitFullscreen: 'Salir de pantalla completa',
    LocaleKeys.kbdTogglePlaylist: 'Mostrar lista de reproducción',
    LocaleKeys.kbdToggleDeveloperLog: 'Registro de desarrollador',
    LocaleKeys.kbdToggleKeyboardBindings: 'Atajos de teclado',
    LocaleKeys.kbdDecreaseSpeed: 'Reducir velocidad',
    LocaleKeys.kbdIncreaseSpeed: 'Aumentar velocidad',
    LocaleKeys.kbdJumpToTime: 'Saltar a tiempo',
    LocaleKeys.kbdNextTrack: 'Pista siguiente',
    LocaleKeys.kbdPreviousTrack: 'Pista anterior',
    LocaleKeys.kbdDeleteAndSkip:
        'Eliminar elemento de la lista y saltar al siguiente',
    LocaleKeys.kbdShufflePlaylist: 'Reproducción aleatoria',
    LocaleKeys.kbdAddBookmark: 'Añadir marcador',
    LocaleKeys.kbdNextBookmark: 'Ir al marcador siguiente',
    LocaleKeys.kbdPreviousBookmark: 'Ir al marcador anterior',
    LocaleKeys.kbdToggleBookmarkList: 'Mostrar lista de marcadores',
    LocaleKeys.kbdAddAbLoopSegment: 'Añadir segmento de bucle A-B',
    LocaleKeys.kbdToggleAbLoopOverlay: 'Mostrar panel de bucle A-B',
    LocaleKeys.kbdToggleAbLoopPlayback: 'Iniciar/Detener el bucle A-B',
    LocaleKeys.kbdPreviousAbLoopSegment: 'Ir al segmento de bucle A-B anterior',
    LocaleKeys.kbdNextAbLoopSegment: 'Ir al segmento de bucle A-B siguiente',
    LocaleKeys.kbdExportAbLoops: 'Exportar bucles A-B a archivo PBF',

    // Bucle A-B
    LocaleKeys.abLoopSegments: 'Segmentos de bucle A-B',
    LocaleKeys.abLoopNoVideo: 'Sin vídeo',
    LocaleKeys.abLoopActive: 'ACTIVO',
    LocaleKeys.abLoopInactive: 'INACTIVO',
    LocaleKeys.abLoopNewSegment: 'Nuevo segmento...',
    LocaleKeys.abLoopStart: 'Iniciar',
    LocaleKeys.abLoopStop: 'Detener',
    LocaleKeys.abLoopImportPBF: 'Importar PBF',
    LocaleKeys.abLoopExportPBF: 'Exportar PBF',
    LocaleKeys.abLoopClearAll: 'Borrar todo',
    LocaleKeys.abLoopEmptyTitle: 'Aún no hay segmentos de bucle A-B',
    LocaleKeys.abLoopEmptyHint:
        'Pulse Ctrl+L o haga clic en «Nuevo segmento»\npara configurar y añadir un segmento',
    LocaleKeys.abLoopKeyNew: 'Nuevo',
    LocaleKeys.abLoopKeyToggle: 'Alternar',
    LocaleKeys.abLoopKeyPrev: 'Ant.',
    LocaleKeys.abLoopKeyNext: 'Sig.',
    LocaleKeys.abLoopJumpToSegment: 'Ir al segmento',
    LocaleKeys.abLoopEditSegment: 'Editar segmento',
    LocaleKeys.abLoopDeleteSegment: 'Eliminar segmento',

    // Editor de segmento A-B
    LocaleKeys.abLoopEditorEditTitle: 'Editar segmento de bucle A-B',
    LocaleKeys.abLoopEditorAddTitle: 'Añadir segmento de bucle A-B',
    LocaleKeys.abLoopEditorPointA: 'Punto A (hora de inicio)',
    LocaleKeys.abLoopEditorHhmmss: 'HH:MM:SS',
    LocaleKeys.abLoopEditorUseCurrentPosition: 'Usar posición actual',
    LocaleKeys.abLoopEditorDuration: 'Duración (segundos)',
    LocaleKeys.abLoopEditorDurationHint: 'p. ej., 5,5 para 5,5 segundos',
    LocaleKeys.abLoopEditorSec: 'seguidos',
    LocaleKeys.abLoopEditorLoopCount: 'Número de bucles',
    LocaleKeys.abLoopEditorLoopCountHint: 'Número de repeticiones',
    LocaleKeys.abLoopEditorEnableRepeatDelay: 'Activar retardo de repetición',
    LocaleKeys.abLoopEditorRepeatDelay: 'Retardo de repetición (milisegundos)',
    LocaleKeys.abLoopEditorRepeatDelayHint:
        'Duración de la pausa en el último fotograma',
    LocaleKeys.abLoopEditorTitle: 'Título (opcional)',
    LocaleKeys.abLoopEditorTitleHint: 'Descripción o etiqueta del segmento',
    LocaleKeys.abLoopEditorUpdate: 'Actualizar',
    LocaleKeys.abLoopEditorAdd: 'Añadir',
    LocaleKeys.abLoopEditorInvalidLoopCount: 'Número de bucles no válido',
    LocaleKeys.abLoopEditorInvalidLoopCountMsg:
        'El número de bucles debe ser al menos 1',
    LocaleKeys.abLoopEditorInvalidDuration: 'Duración no válida',
    LocaleKeys.abLoopEditorInvalidDurationMsg:
        'La duración debe ser de al menos 0,1 segundos',
    LocaleKeys.abLoopEditorInvalidInput: 'Entrada no válida',
    LocaleKeys.abLoopEditorInvalidInputMsg:
        'Compruebe sus valores de entrada: %s',

    // Marcadores
    LocaleKeys.bookmarkTitle: 'Marcadores',
    LocaleKeys.bookmarkEmptyTitle: 'Aún no hay marcadores',
    LocaleKeys.bookmarkEmptyHint:
        'Pulse Ctrl+B para añadir un marcador\nen la posición actual',
    LocaleKeys.bookmarkKeyAdd: 'Añadir',
    LocaleKeys.bookmarkKeyNext: 'Sig.',
    LocaleKeys.bookmarkKeyPrevious: 'Ant.',
    LocaleKeys.bookmarkDefaultName: 'Marcador %d',
    LocaleKeys.bookmarkEnterName: 'Introducir nombre del marcador',
    LocaleKeys.bookmarkJumpToTooltip: 'Ir al marcador',
    LocaleKeys.bookmarkEditNameTooltip: 'Editar nombre',
    LocaleKeys.bookmarkDeleteTooltip: 'Eliminar marcador',
    LocaleKeys.bookmarkClearAllTooltip: 'Borrar todos los marcadores',

    // Audio
    LocaleKeys.audioTrack: 'Pista %d',

    // Lista de reproducción
    LocaleKeys.playlistTitle: 'Lista de reproducción',
    LocaleKeys.playlistAddNewPlaylist: 'Añadir nueva lista de reproducción',
    LocaleKeys.playlistName: 'Nombre de la lista',
    LocaleKeys.playlistNoFolderSelected:
        'No se ha seleccionado ninguna carpeta',
    LocaleKeys.playlistBrowse: 'Explorar',
    LocaleKeys.playlistCreatePlaylist: 'Crear lista de reproducción',

    // Álbum
    LocaleKeys.albumPlay: 'Reproducir',
    LocaleKeys.albumShowInFinder: 'Mostrar en Finder',
    LocaleKeys.albumShowInExplorer: 'Mostrar en Explorador',
    LocaleKeys.albumCopyFilePath: 'Copiar ruta del archivo',
    LocaleKeys.albumFilePath: 'Ruta del archivo',
    LocaleKeys.albumFileProperties: 'Propiedades del archivo',
    LocaleKeys.albumRemoveFromPlaylist: 'Quitar de la lista de reproducción',
    LocaleKeys.albumDeleteFromDisk: 'Eliminar del disco',
    LocaleKeys.albumMoveToTrash: 'Mover a la papelera',
    LocaleKeys.albumName: 'Nombre:',
    LocaleKeys.albumFormat: 'Formato:',
    LocaleKeys.albumSize: 'Tamaño:',
    LocaleKeys.albumModified: 'Modificado:',
    LocaleKeys.albumLocation: 'Ubicación:',
    LocaleKeys.albumNa: 'N/D',
    LocaleKeys.albumFileNotFound: 'No se ha encontrado el archivo',
    LocaleKeys.albumFailedGetProperties:
        'Error al obtener las propiedades del archivo',

    // Acerca de
    LocaleKeys.aboutViewOnGitHub: 'Ver en GitHub',
    LocaleKeys.aboutVersion: 'Versión %s',

    // Registro de desarrollador
    LocaleKeys.devLogTitle: 'Registro de desarrollador',
    LocaleKeys.devLogClearLogs: 'Borrar registros',
  };
}
