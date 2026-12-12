import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.ui.FlxBar;
import flixel.util.FlxColor;
import funkin.backend.assets.Paths;
import funkin.game.Character;
import openfl.utils.Assets;

var camLoading:FlxCamera;
var loadingBG:FlxSprite;
var songTitleText:FlxText;
var statusText:FlxText;
var fileText:FlxText;
var tipText:FlxText;
var progressBar:FlxBar;
var barBorder:FlxSprite;

var isPreloading:Bool = true;
var finishingPreload:Bool = false;
var preloadQueue:Array<Dynamic> = [];
var totalAssets:Int = 0;
var loadedAssets:Int = 0;
var smoothPercent:Float = 0;

function postCreate() {
    // 1. Cámara dedicada encima de todo
    camLoading = new FlxCamera();
    camLoading.bgColor = FlxColor.TRANSPARENT;
    FlxG.cameras.add(camLoading, false);

    // 2. Fondo de carga
    loadingBG = new FlxSprite();
    if (Assets.exists(Paths.image("menus/loadingBG"))) {
        loadingBG.loadGraphic(Paths.image("menus/loadingBG"));
        loadingBG.setGraphicSize(FlxG.width, FlxG.height);
        loadingBG.updateHitbox();
    } else {
        loadingBG.makeGraphic(FlxG.width, FlxG.height, 0xFF0E0E14);
    }
    loadingBG.scrollFactor.set();
    loadingBG.screenCenter();
    loadingBG.cameras = [camLoading];
    add(loadingBG);

    // 3. Título de la canción actual
    var displaySong = (PlayState.SONG != null && PlayState.SONG.meta != null) ? PlayState.SONG.meta.displayName : "Cargando...";
    songTitleText = new FlxText(0, FlxG.height * 0.33, FlxG.width, displaySong.toUpperCase(), 42);
    songTitleText.setFormat(Paths.font("vcr.ttf"), 42, FlxColor.WHITE, "center");
    songTitleText.setBorderStyle(FlxTextBorderStyle.OUTLINE, FlxColor.BLACK, 3);
    songTitleText.scrollFactor.set();
    songTitleText.cameras = [camLoading];
    add(songTitleText);

    // 4. Borde y barra de progreso
    var barWidth:Int = 660;
    var barHeight:Int = 22;

    barBorder = new FlxSprite().makeGraphic(barWidth + 8, barHeight + 8, FlxColor.WHITE);
    barBorder.screenCenter();
    barBorder.y += 10;
    barBorder.scrollFactor.set();
    barBorder.cameras = [camLoading];
    add(barBorder);

    progressBar = new FlxBar(barBorder.x + 4, barBorder.y + 4, FlxBarFillDirection.LEFT_TO_RIGHT, barWidth, barHeight, null, "", 0, 100);
    progressBar.createFilledBar(0xFF1E1E2A, 0xFFFFFFFF);
    progressBar.value = 0;
    progressBar.scrollFactor.set();
    progressBar.cameras = [camLoading];
    add(progressBar);

    // 5. Porcentaje general y contador (ej. "Cargando... 45% (9/20)")
    statusText = new FlxText(0, barBorder.y + barHeight + 16, FlxG.width, "Preparando... 0%", 22);
    statusText.setFormat(Paths.font("vcr.ttf"), 22, FlxColor.WHITE, "center");
    statusText.setBorderStyle(FlxTextBorderStyle.OUTLINE, FlxColor.BLACK, 2);
    statusText.scrollFactor.set();
    statusText.cameras = [camLoading];
    add(statusText);

    // 6. Texto específico de qué archivo se está cargando en este momento
    fileText = new FlxText(0, statusText.y + 32, FlxG.width, "Escaneando archivos...", 18);
    fileText.setFormat(Paths.font("vcr.ttf"), 18, 0xFFA5B4FC, "center");
    fileText.setBorderStyle(FlxTextBorderStyle.OUTLINE, FlxColor.BLACK, 2);
    fileText.scrollFactor.set();
    fileText.cameras = [camLoading];
    add(fileText);

    // 7. Consejo inferior
    var tips = [
        "Precargando texturas en memoria de video...",
        "Optimizando personajes y escenarios...",
        "Evitando tirones durante el combate..."
    ];
    tipText = new FlxText(0, FlxG.height - 50, FlxG.width, tips[FlxG.random.int(0, tips.length - 1)], 16);
    tipText.setFormat(Paths.font("vcr.ttf"), 16, 0xFF888899, "center");
    tipText.scrollFactor.set();
    tipText.cameras = [camLoading];
    add(tipText);

    canPause = false;

    // 8. Recopilamos la lista real de assets
    buildPreloadQueue();
    totalAssets = preloadQueue.length;
}

function onStartCountdown(event) {
    if (isPreloading) {
        event.cancel();
    }
}

function addFolderImages(folderPath:String, categoryLabel:String) {
    // Codename Engine usa "assets/..." como prefijo virtual para escanear tanto assets base como mods
    var files = Paths.getFolderContent("assets/" + folderPath, true, true);
    if (files == null) return;

    for (file in files) {
        if (StringTools.endsWith(file, ".png")) {
            // Limpiamos "assets/images/" y ".png" para dejar la ruta lista para Paths.image()
            var cleanPath = StringTools.replace(file, "assets/images/", "");
            cleanPath = StringTools.replace(cleanPath, "images/", "");
            cleanPath = cleanPath.substr(0, cleanPath.length - 4);
            preloadQueue.push({
                type: "image",
                path: cleanPath,
                label: categoryLabel + ": " + cleanPath + ".png"
            });
        }
    }
}

function buildPreloadQueue() {
    // A. Personajes base de la canción y personajes extra en eventos
    var addedChars:Array<String> = [];

    if (PlayState.SONG != null) {
        // Personajes principales
        for (c in [PlayState.SONG.player1, PlayState.SONG.player2, PlayState.SONG.gfVersion]) {
            if (c != null && c != "" && addedChars.indexOf(c) == -1) {
                addedChars.push(c);
                preloadQueue.push({type: "character", path: c, label: "Personaje: " + c});
            }
        }

        // Eventos Change Character
        if (PlayState.SONG.events != null) {
            for (event in PlayState.SONG.events) {
                if (event.name == "Change Character" && event.params != null && event.params.length > 1) {
                    var charName:String = Std.string(event.params[1]);
                    if (charName != "" && addedChars.indexOf(charName) == -1) {
                        addedChars.push(charName);
                        preloadQueue.push({type: "character", path: charName, label: "Personaje extra: " + charName});
                    }
                }
            }
        }
    }

    // B. Todas las imágenes del stage actual (ej. verity, hell, etc.)
    if (curStage != null && curStage != "") {
        addFolderImages("images/stages/" + curStage, "Escenario (" + curStage + ")");
    }

    // C. Assets dentro de la carpeta de la canción
    if (PlayState.SONG != null && PlayState.SONG.meta != null) {
        var songName = PlayState.SONG.meta.name.toLowerCase();
        var songFiles = Paths.getFolderContent("assets/songs/" + songName, true, true);
        if (songFiles != null) {
            for (file in songFiles) {
                if (StringTools.endsWith(file, ".png")) {
                    var cleanPath = StringTools.replace(file, "assets/images/", "");
                    cleanPath = StringTools.replace(cleanPath, "images/", "");
                    cleanPath = cleanPath.substr(0, cleanPath.length - 4);
                    preloadQueue.push({type: "image", path: cleanPath, label: "Canción: " + cleanPath + ".png"});
                } else if (StringTools.endsWith(file, ".ogg")) {
                    preloadQueue.push({type: "sound", path: file, label: "Audio: " + file});
                }
            }
        }
    }

    // D. Sonidos comunes de gameplay
    for (snd in ["missnote1", "missnote2", "missnote3"]) {
        preloadQueue.push({type: "sound_game", path: snd, label: "Sonido: " + snd + ".ogg"});
    }
}

function update(elapsed:Float) {
    if (!isPreloading || finishingPreload) return;

    // Procesamos 1 asset por frame para que el texto de archivo sea legible
    if (preloadQueue.length > 0) {
        var item = preloadQueue.shift();
        var currentNum = loadedAssets + 1;
        var pct = (totalAssets > 0) ? Math.floor((currentNum / totalAssets) * 100) : 100;

        if (statusText != null) {
            statusText.text = "Cargando... " + pct + "% (" + currentNum + "/" + totalAssets + ")";
        }
        if (fileText != null) {
            fileText.text = item.label;
        }

        cacheAsset(item);
        loadedAssets++;
    } else {
        startFinishTransition();
    }

    // Interpolación suave de la barra
    var realPct:Float = (totalAssets > 0) ? (loadedAssets / totalAssets) * 100 : 100;
    smoothPercent += (realPct - smoothPercent) * Math.min(1, elapsed * 18);
    if (progressBar != null) progressBar.value = smoothPercent;
}

function cacheAsset(item:Dynamic) {
    try {
        switch (item.type) {
            case "image":
                var graphic = Paths.image(item.path);
                if (graphic != null) {
                    graphic.persist = true;
                    var dummy = new FlxSprite().loadGraphic(graphic);
                    dummy.drawFrame(true);
                }
            case "character":
                var tempChar = new Character(0, 0, item.path, false);
                tempChar.drawFrame(true);
                tempChar.destroy();
            case "sound_game":
                FlxG.sound.cache(Paths.sound(item.path));
            case "sound":
                if (Assets.exists(item.path)) {
                    FlxG.sound.cache(item.path);
                }
        }
    } catch (e:Dynamic) {
        trace("[Precarga] Omitido: " + item.path + " -> " + e);
    }
}

function startFinishTransition() {
    finishingPreload = true;
    if (progressBar != null) progressBar.value = 100;
    if (statusText != null) statusText.text = "¡Completado! 100% (" + totalAssets + "/" + totalAssets + ")";
    if (fileText != null) fileText.text = "Iniciando canción...";

    FlxTween.tween(camLoading, {alpha: 0}, 0.35, {
        startDelay: 0.25,
        ease: FlxEase.quadOut,
        onComplete: function(_) {
            cleanupAndStart();
        }
    });
}

function cleanupAndStart() {
    isPreloading = false;
    canPause = true;

    for (obj in [loadingBG, songTitleText, barBorder, progressBar, statusText, fileText, tipText]) {
        if (obj != null) {
            remove(obj);
            obj.destroy();
        }
    }

    if (camLoading != null) {
        FlxG.cameras.remove(camLoading, true);
    }

    startCountdown();
}