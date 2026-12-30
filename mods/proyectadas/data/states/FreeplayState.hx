import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxCamera;
import flixel.math.FlxMath;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import funkin.menus.MainMenuState;
import funkin.menus.FreeplayState;
import funkin.game.PlayState;
import funkin.savedata.FunkinSave;

var customSongList:Array<Dynamic> = [
    {name: "Come closer", cover: "come_closer", diff: "hard", dialogue: [
        {text: "Hola!", anim: "happy", sound: "verity1"}, 
        {text: "Soy Verity!", anim: "happy", sound: "verity1"},
        {text: "Tu amigo y asistente personal!", anim: "happy"},
        {text: "Preguntame lo que sea!", anim: "happy"},
        {text: "Yo lo se todo!", anim: "happy", sound: "verity1", speed: 0.1}
    ]},
    {name: "Perkality", cover: "perkality", diff: "hard", dialogue: [
        {text: "Todo el día en mi habitación...", anim: "shy", speed: 0.06}, 
        {text: "La mitosis es un proceso muy curioso", anim: "uuhh", sound: "verity1", speed: 0.02}, 
        {text: "Y mas complicado es intentar explicarselo a alguien! (Al menos no para mi)", anim: "happy", sound: "verity1"},
        {text: "Umm...", anim: "shy", speed: 0.08},
        {text: "Imaginate explicar la mitosis a otra persona...", anim: "uuh"},
        {text: "Y que termines perkeandote...", anim: "blush"}
    ]}, 
    {name: "For you someday", cover: "for_you_someday", diff: "hard", dialogue: [
        {text: "Oh...", anim: "shy", speed: 0.08}, 
        {text: "E-estoy un poco preocupado", anim: "blush", speed: 0.05},
        {text: "Y-yo tengo que...", anim: "sad", speed: 0.07},
        {text: "Tengo que ir a hacer algo...", anim: "blush", speed: 0.05},
        {text: "Esperame aquí, ¿vale?", anim: "shy"},
        {text: "... ... ...", anim: "mad", speed: 0.15},
        {text: "Podrías comenzar a jugar ya?", anim: "mad", sound: "verity1", speed: 0.025}
    ]}, 
    {name: "Hell of a ride", cover: "hell_of_a_ride", diff: "hard", dialogue: [
        {text: "Patrón...", anim: "laugh", sound: "verity1"}, 
        {text: "Si ant es hormiga en inglés", anim: "shy"},
        {text: "Y onion en cebolla", anim: "shy"},
        {text: "¿Antonio es una hormiga encebollada?", anim: "uuhh", sound: "verity1"}
    ]}, 
    {name: "Powerscaling!", cover: "powerscaling", diff: "hard", dialogue: [
        {text: "Umm...", anim: "uuhh", speed: 0.08}, 
        {text: "Esta tampoco está acabada", anim: "mad"},
        {text: "Solo... no sigas jugando", anim: "shy", speed: 0.06},
        {text: "Ni voy a dejarte jugar mas!", anim: "mad", sound: "verity1", speed: 0.025},
        {text: "...", anim: "idle", speed: 0.2},
        {text: "ADIOS", anim: "laugh", sound: "verity1", speed: 0.08}
    ]}
];

// Diálogo de presentación de Verity cuando termina la intro y aparece tras el flash
var introDialogue:Array<Dynamic> = [
    {text: "¡Ta-dá!", anim: "happy", sound: "verity1", speed: 0.035},
    {text: "Soy Verity!", anim: "happy", sound: "verity1"},
    {text: "Tu amigo y asistente personal!", anim: "happy"},
    {text: "Preguntame lo que sea!", anim: "happy"},
    {text: "Yo lo se todo!", anim: "happy", sound: "verity1", speed: 0.1},
    {text: "¡Elige una canción cuando estés listo!", anim: "happy"}
];

// Diálogos aleatorios cuando insistes en entrar a una canción bloqueada (que NO sea de la demo)
var lockedDialogues:Array<Array<Dynamic>> = [
    [
        {text: "HEY, DETENTE!", anim: "mad", sound: "verity1", speed: 0.025},
        {text: "Recuerda que solo es una demostración", anim: "mad"},
        {text: "aún no puedes ver esto", anim: "shy"}
    ],
    [
        {text: "Oye...", anim: "uuhh", speed: 0.07},
        {text: "Si, sobre eso...", anim: "shy"},
        {text: "No creo que quieras ver una canción sin terminar aún...", anim: "blush"}
    ],
    [
        {text: "¿En serio vas a seguir spammeando enter?", anim: "mad", sound: "verity1", speed: 0.03},
        {text: "Está BLOQUEADA, jugador.", anim: "mad"}
    ]
];

// Diálogo especial al terminar la demo (completar "For you someday")
var demoEndDialogue:Array<Dynamic> = [
    {text: "¡Ey!", anim: "happy", sound: "verity1", speed: 0.035},
    {text: "Terminaste todas las canciones de esta demo...", anim: "uuhh", speed: 0.07},
    {text: "Muchas gracias por jugar, de verdad.", anim: "happy"},
    {text: "Aún faltan muchas cosas por agregar,", anim: "shy"},
    {text: "¡Así que nos vemos pronto!", anim: "laugh", sound: "verity1"}
];

var lockedAttempts:Int = 0;

var curSelectedCustom:Int = 0;

// Selector de dificultad (solo fácil y difícil, flechas arriba y abajo)
var diffList:Array<String> = ["easy", "hard"];
var diffLabels:Array<String> = ["FACIL", "DIFICIL"];
var curDiff:Int = 1; // Empieza en "hard" (1). Pon 0 si quieres que empiece en "easy"
var diffText:FlxText;
var diffArrowUp:FlxText;
var diffArrowDown:FlxText;

var customBG:FlxSprite;
var verity:FlxSprite;
var introBox:FlxSprite; // Sprite "box" que se muestra durante la intro
var isPlayingIntro:Bool = false;
var introShakeTimer:Float = 0;
var introBoxBaseX:Float = 0;
var introBoxBaseY:Float = 0;

var coverSprites:Array<FlxSprite> = [];
var coverBaseScales:Array<Float> = [];
var coverFrame:FlxSprite;
var frameBaseScale:Float = 1.0;

// Verity here
var verityNormalY:Float = 140;   // Centrado cuando navegas
var verityDialogueY:Float = 50;  // Arriba cuando hablas

// FlECHITAS MÁGICAS DE LOS LADOS (canciones)
var arrowLeft:FlxText;
var arrowRight:FlxText;
var coverCenterX:Float = 760;
var coverNormalY:Float = 215;    // Centrado cuando navegas
var coverDialogueY:Float = 120;  // Arriba cuando hablas
var coverCenterY:Float = 215;    // Posición activa (se anima entre ambas)

var dialogueBox:FlxSprite;
var boxBorder:FlxSprite;
var dialogueText:FlxText;
var hasCustomBoxAsset:Bool = false;
var boxTargetY:Float = 420;
var textTargetY:Float = 485;

var isDialoguing:Bool = false;
var replayingDialogue:Bool = false;
var isTransitioning:Bool = false;
var textFinished:Bool = false;
var dialoguePages:Array<Dynamic> = [];
var currentPage:Int = 0;
var targetText:String = "";
var currentVoice:String = "verity2";
var currentTextIndex:Int = 0;
var textTimer:Float = 0;
var textDelay:Float = 0.04;
var inputCooldown:Float = 0;

var unlockedStatus:Array<Bool> = [];

// Botón de repetir diálogo
var rewatchButton:FlxSprite;
var rewatchLabel:FlxText;
var rewatchButtonShown:Bool = false;
var rewatchBaseScale:Float = 0.5;
var rewatchFadeTween:FlxTween;
var hasCustomChatAsset:Bool = false;

// Controles de mobail
var isMobile:Bool = false;
var camTouch:FlxCamera;
var btnLeft:FlxSprite;
var btnRight:FlxSprite;
var btnAccept:FlxSprite;
var btnBack:FlxSprite;

// Variables para la música (normal o navideña)
var isChristmas:Bool = false;
var menuIntroMusic:String = 'freeplay-intro';
var menuLoopMusic:String = 'freeplay';
var menuEndMusic:String = 'freeplay-end';

// Modo demo (true = Perkality inicial, For you someday se desbloquea al pasar Perkality)
var demo:Bool = true;

function postCreate() {
    disableAutoUpdate = true;

    #if (android || mobile)
    isMobile = true;
    #end

    FlxG.camera.follow(null);
    FlxG.camera.scroll.set(0, 0);

    // Si demo está activo, borrar partidas anteriores al 20 de diciembre de 2026
    // (en Haxe, diciembre es el mes 11)
    if (demo) {
        var cutoffTime = new Date(2026, 11, 20, 0, 0, 0).getTime();
        var savedTime:Float = FlxG.save.data.demoSaveTimestamp != null ? FlxG.save.data.demoSaveTimestamp : 0;

        if (savedTime < cutoffTime) {
            FlxG.save.data.visitedVerityFreeplay = false;
            FlxG.save.data.seenDemoEndDialogue = false;
            FlxG.save.data.demoSaveTimestamp = Date.now().getTime();

            for (song in customSongList) {
                for (d in diffList) {
                    var entry = FunkinSave.getSongHighscore(song.name, d);
                    if (entry != null) entry.score = 0;
                }
            }
            FlxG.save.flush();
        }
    }

    // Comprobar si es del 20 al 31 de diciembre (en Haxe, diciembre es el mes 11)
    var today = Date.now();
    isChristmas = (today.getMonth() == 11 && today.getDate() >= 20 && today.getDate() <= 31);

    if (isChristmas) {
        menuIntroMusic = 'intro-crismas';
        menuLoopMusic = 'freeplay-crismas';
        menuEndMusic = 'end-crismas';
    }

    // Fondo del freepay
    customBG = new FlxSprite();
    if (Assets.exists(Paths.image('menus/freeplayBG'))) {
        customBG.loadGraphic(Paths.image('menus/freeplayBG'));
        customBG.setGraphicSize(FlxG.width, FlxG.height);
        customBG.updateHitbox();
    } else {
        customBG.makeGraphic(FlxG.width, FlxG.height, 0xFF1A1A2E);
    }
    customBG.screenCenter();
    customBG.antialiasing = true;
    add(customBG);

    // 2. Marco decorativo DETRÁS de las portadas (agregado antes que coverSprites)
    coverFrame = new FlxSprite(coverCenterX, coverCenterY);
    if (Assets.exists(Paths.image('menus/covers/frame'))) {
        coverFrame.loadGraphic(Paths.image('menus/covers/frame'));
        coverFrame.setGraphicSize(280, 280);
        coverFrame.updateHitbox();
        frameBaseScale = coverFrame.scale.x;
    } else {
        coverFrame.makeGraphic(266, 266, 0x00000000, true);
        coverFrame.pixels.fillRect(new openfl.geom.Rectangle(0, 0, 266, 10), 0xFFFFFFFF);
        coverFrame.pixels.fillRect(new openfl.geom.Rectangle(0, 256, 266, 10), 0xFFFFFFFF);
        coverFrame.pixels.fillRect(new openfl.geom.Rectangle(0, 0, 10, 266), 0xFFFFFFFF);
        coverFrame.pixels.fillRect(new openfl.geom.Rectangle(256, 0, 10, 266), 0xFFFFFFFF);
        coverFrame.dirty = true;
        frameBaseScale = 1.0;
    }
    coverFrame.antialiasing = true;
    add(coverFrame);

    // 2.5 Las imágenes del diablazo (se dibujan ENCIMA del marco)
    for (i in 0...customSongList.length) {
        var isUnlocked = true;
        var songName = customSongList[i].name;

        if (demo) {
            if (songName == "Perkality") {
                isUnlocked = true;
            } else if (songName == "For you someday") {
                var perkalityEasy = FunkinSave.getSongHighscore("Perkality", "easy");
                var perkalityHard = FunkinSave.getSongHighscore("Perkality", "hard");
                isUnlocked = (perkalityEasy.score > 0 || perkalityHard.score > 0);
            } else {
                isUnlocked = false;
            }
        } else if (i > 0) {
            var prevSong = customSongList[i - 1];
            var entry = FunkinSave.getSongHighscore(prevSong.name, prevSong.diff); 
            if (entry.score <= 0) isUnlocked = false; 
        }
        unlockedStatus.push(isUnlocked);

        var banner = new FlxSprite(coverCenterX, coverCenterY);
        var coverPath = 'menus/covers/' + customSongList[i].cover;
        var lockedPath = 'menus/covers/locked';
        var bScale:Float = 1.0;

        if (isUnlocked) {
            if (Assets.exists(Paths.image(coverPath))) {
                banner.loadGraphic(Paths.image(coverPath));
                banner.setGraphicSize(250, 250);
                banner.updateHitbox();
                bScale = banner.scale.x;
            } else {
                banner.makeGraphic(250, 250, 0xFF00AAFF);
                bScale = 1.0;
            }
        } else {
            if (Assets.exists(Paths.image(lockedPath))) {
                banner.loadGraphic(Paths.image(lockedPath));
                banner.setGraphicSize(250, 250);
                banner.updateHitbox();
                bScale = banner.scale.x;
            } else {
                banner.makeGraphic(250, 250, 0xFF333333);
                bScale = 1.0;
            }
        }
        
        banner.antialiasing = true;
        banner.visible = false;
        add(banner); 
        coverSprites.push(banner);
        coverBaseScales.push(bScale);
    }

    // 3. Flechas indicadoras a los costados de la portada (<  [Portada]  >)
    arrowLeft = new FlxText(coverCenterX - 95, coverCenterY + 85, 70, "<", 64);
    arrowLeft.setFormat(Paths.font("Minecraftia.ttf"), 64, 0xFFFFFFFF, "center");
    arrowLeft.borderSize = 3;
    arrowLeft.borderColor = 0xFF000000;
    add(arrowLeft);

    arrowRight = new FlxText(coverCenterX + 275, coverCenterY + 85, 70, ">", 64);
    arrowRight.setFormat(Paths.font("Minecraftia.ttf"), 64, 0xFFFFFFFF, "center");
    arrowRight.borderSize = 3;
    arrowRight.borderColor = 0xFF000000;
    add(arrowRight);

    // Texto selector de dificultad debajo de la portada (movido más abajo)
    diffArrowUp = new FlxText(coverCenterX - 50, coverCenterY + 287, 350, "^", 28);
    diffArrowUp.setFormat(Paths.font("Minecraftia.ttf"), 28, 0xFFFFFFFF, "center");
    diffArrowUp.borderSize = 2;
    diffArrowUp.borderColor = 0xFF000000;
    add(diffArrowUp);

    diffText = new FlxText(coverCenterX - 50, coverCenterY + 315, 350, "", 30);
    diffText.setFormat(Paths.font("Minecraftia.ttf"), 30, 0xFFFF4444, "center");
    diffText.borderSize = 3;
    diffText.borderColor = 0xFF000000;
    add(diffText);

    diffArrowDown = new FlxText(coverCenterX - 50, coverCenterY + 349, 350, "v", 24);
    diffArrowDown.setFormat(Paths.font("Minecraftia.ttf"), 24, 0xFFFFFFFF, "center");
    diffArrowDown.borderSize = 2;
    diffArrowDown.borderColor = 0xFF000000;
    add(diffArrowDown);

    updateDiffText();

    // 4. Verity (empieza centrado)
    verity = new FlxSprite(30, verityNormalY);
    verity.frames = Paths.getSparrowAtlas('menus/verity'); 
    
    verity.animation.addByPrefix('blush', 'blush', 1, true);
    verity.animation.addByPrefix('happy', 'happy', 1, true);
    verity.animation.addByPrefix('idle', 'idle', 4, true);
    verity.animation.addByPrefix('laugh', 'laugh', 1, true);
    verity.animation.addByPrefix('mad', 'mad', 1, true);
    verity.animation.addByPrefix('sad', 'sad', 1, true);
    verity.animation.addByPrefix('shy', 'shy', 1, true);
    verity.animation.addByPrefix('uuhh', 'uuhh', 1, true);
    
    verity.animation.play('idle');
    verity.antialiasing = true;
    verity.updateHitbox();
    verity.origin.y = verity.height; 
    add(verity);

    // 4.5 Sprite "box" para la intro (proporción original y centrada)
    introBox = new FlxSprite(0, 0);
    if (Assets.exists(Paths.image('menus/box'))) {
        introBox.loadGraphic(Paths.image('menus/box'));
        // Si la quieres más grande o más chica, cambia este número (ej. 1.0, 1.5, 2.0)
        introBox.scale.set(1.0, 1.0);
        introBox.updateHitbox();
    } else {
        introBox.makeGraphic(250, 250, 0xFF8B5A2B);
    }
    introBox.antialiasing = false;
    introBox.screenCenter();
    introBoxBaseX = introBox.x;
    introBoxBaseY = introBox.y;
    introBox.visible = false;
    add(introBox);

    // 5. Botón de repetir diálogo (debajo de Verity)
    createRewatchButton();

    // 6. Caja de diálogo (1200 x 300 posicionada abajo)
    boxBorder = new FlxSprite(36, 496).makeGraphic(1208, 188, 0xFFFFFFFF);
    boxBorder.visible = false;
    add(boxBorder);

    dialogueBox = new FlxSprite(40, boxTargetY);
    if (Assets.exists(Paths.image('menus/dialogueBox'))) {
        hasCustomBoxAsset = true;
        dialogueBox.loadGraphic(Paths.image('menus/dialogueBox'));
        dialogueBox.setGraphicSize(1200, 300);
        dialogueBox.updateHitbox();
        dialogueBox.antialiasing = false;
        dialogueBox.x = 40;
        dialogueBox.y = FlxG.height - dialogueBox.height - 5; // Pegada abajo con margen
        boxTargetY = dialogueBox.y;
    } else {
        hasCustomBoxAsset = false;
        dialogueBox.makeGraphic(1200, 180, 0xFF000000);
        dialogueBox.alpha = 0.8;
        boxTargetY = 500;
        dialogueBox.y = boxTargetY;
    }
    dialogueBox.visible = false;
    add(dialogueBox);

    if (hasCustomBoxAsset) {
        textTargetY = boxTargetY + 65;
        dialogueText = new FlxText(dialogueBox.x + 95, textTargetY, 1020, "", 32);
        dialogueText.setFormat(Paths.font("Minecraftia.ttf"), 32, 0xFF3E1C0C, "left");
    } else {
        textTargetY = 525;
        dialogueText = new FlxText(75, textTargetY, 1130, "", 38);
        dialogueText.setFormat(Paths.font("Minecraftia.ttf"), 38, 0xFFFFFFFF, "left");
    }
    dialogueText.visible = false;
    add(dialogueText);

    // 7. Controles táctiles horizontales (Solo en Android)
    if (isMobile) {
        setupTouchControls();
    }

    // En modo demo, iniciar en la primera canción desbloqueada ("Perkality")
    if (demo) {
        for (i in 0...customSongList.length) {
            if (unlockedStatus[i]) {
                curSelectedCustom = i;
                break;
            }
        }
    }
    
    changeSelection(0);

    // Freepay (Intro con sprite "box" centrado -> flash -> aparece Verity y se presenta)
    if (FlxG.save.data.visitedVerityFreeplay != true) {
        FlxG.save.data.visitedVerityFreeplay = true;
        FlxG.save.flush();

        isPlayingIntro = true;
        verity.visible = false;
        introBox.visible = true;
        introShakeTimer = 1.2; // Primera sacudida a los 1.2s

        // Ocultar la portada y UI mientras la caja está en el centro
        coverFrame.visible = false;
        if (coverSprites[curSelectedCustom] != null) coverSprites[curSelectedCustom].visible = false;
        arrowLeft.visible = false;
        arrowRight.visible = false;
        diffText.visible = false;
        diffArrowUp.visible = false;
        diffArrowDown.visible = false;

        FlxG.sound.playMusic(Paths.music(menuIntroMusic), 1, false);
        
        if (FlxG.sound.music != null) {
            FlxG.sound.music.onComplete = function() {
                FlxG.sound.playMusic(Paths.music(menuLoopMusic), 1, true);
                if (FlxG.sound.music != null) FlxG.sound.music.onComplete = null;

                isPlayingIntro = false;
                introBox.visible = false;
                verity.visible = true;

                // Volver a mostrar la portada y el marco
                coverFrame.visible = true;
                if (coverSprites[curSelectedCustom] != null) coverSprites[curSelectedCustom].visible = true;

                // Flash de pantalla y presentación de Verity
                FlxG.camera.flash(0xFFFFFFFF, 0.8);
                FlxTween.cancelTweensOf(verity.scale);
                verity.scale.set(0.85, 1.15);
                FlxTween.tween(verity.scale, {x: 1, y: 1}, 0.4, {ease: FlxEase.elasticOut});

                startDialogue(introDialogue, true);
            };
        }
    } else {
        FlxG.sound.playMusic(Paths.music(menuLoopMusic), 1, true);

        // Si completó "For you someday" en modo demo y aún no vio el diálogo final, mostrarlo
        if (demo && FlxG.save.data.seenDemoEndDialogue != true) {
            var fysEasy = FunkinSave.getSongHighscore("For you someday", "easy");
            var fysHard = FunkinSave.getSongHighscore("For you someday", "hard");
            if (fysEasy.score > 0 || fysHard.score > 0) {
                FlxG.save.data.seenDemoEndDialogue = true;
                FlxG.save.flush();
                startDialogue(demoEndDialogue, true);
            }
        }
    }
}

function createRewatchButton():Void {
    rewatchButton = new FlxSprite(0, 0);
    if (Assets.exists(Paths.image("menus/chat"))) {
        hasCustomChatAsset = true;
        rewatchButton.frames = Paths.getSparrowAtlas("menus/chat");
        rewatchButton.animation.addByPrefix("idle", "idle", 4, true);
        rewatchButton.animation.play("idle", true);
        rewatchBaseScale = 0.5;
    } else {
        hasCustomChatAsset = false;
        rewatchButton.makeGraphic(150, 52, 0xFF111111);
        rewatchBaseScale = 1.0;
    }

    rewatchButton.antialiasing = true;
    rewatchButton.scale.set(rewatchBaseScale, rewatchBaseScale);
    rewatchButton.updateHitbox();

    rewatchButton.x = verity.x + (verity.width / 2) - (rewatchButton.width / 2);
    rewatchButton.y = verity.y + verity.height + 15;
    if (rewatchButton.y > FlxG.height - 80) rewatchButton.y = FlxG.height - 80;

    rewatchButton.alpha = 0;
    rewatchButton.visible = false;
    rewatchButton.active = false;
    add(rewatchButton);

    if (!hasCustomChatAsset) {
        rewatchLabel = new FlxText(rewatchButton.x, rewatchButton.y + 10, rewatchButton.width, "[R] Hablar", 22);
        rewatchLabel.setFormat(Paths.font("Minecraftia.ttf"), 22, 0xFF00AAFF, "center");
        rewatchLabel.alpha = 0;
        rewatchLabel.visible = false;
        add(rewatchLabel);
    }
}

function canRewatchCurrentSong():Bool {
    if (!unlockedStatus[curSelectedCustom]) return false;
    var songData = customSongList[curSelectedCustom];
    if (songData.dialogue == null || songData.dialogue.length == 0) return false;
    var entryEasy = FunkinSave.getSongHighscore(songData.name, "easy");
    var entryHard = FunkinSave.getSongHighscore(songData.name, "hard");
    return (entryEasy.score > 0 || entryHard.score > 0);
}

function isMouseOverSprite(spr:FlxSprite):Bool {
    if (spr == null || !spr.visible) return false;
    var mx = FlxG.mouse.screenX;
    var my = FlxG.mouse.screenY;
    return (mx >= spr.x && mx <= spr.x + spr.width
         && my >= spr.y && my <= spr.y + spr.height);
}

function updateRewatchButton():Void {
    if (rewatchButton == null) return;

    var shouldShow = canRewatchCurrentSong()
        && !isDialoguing
        && !isTransitioning
        && !isPlayingIntro
        && !replayingDialogue;

    rewatchButton.active = shouldShow;
    if (shouldShow == rewatchButtonShown) return;

    rewatchButtonShown = shouldShow;

    if (rewatchFadeTween != null) rewatchFadeTween.cancel();

    if (shouldShow) {
        rewatchButton.visible = true;
        rewatchButton.alpha = 0;
        if (rewatchLabel != null) {
            rewatchLabel.visible = true;
            rewatchLabel.alpha = 0;
            FlxTween.tween(rewatchLabel, {alpha: 1}, 0.25, {ease: FlxEase.quadOut});
        }
        rewatchFadeTween = FlxTween.tween(rewatchButton, {alpha: 0.85}, 0.25, {ease: FlxEase.quadOut});
    } else {
        if (rewatchLabel != null) {
            FlxTween.tween(rewatchLabel, {alpha: 0}, 0.2, {
                ease: FlxEase.quadIn,
                onComplete: function(t:FlxTween) {
                    if (!rewatchButtonShown && rewatchLabel != null) rewatchLabel.visible = false;
                }
            });
        }
        rewatchFadeTween = FlxTween.tween(rewatchButton, {alpha: 0}, 0.2, {
            ease: FlxEase.quadIn,
            onComplete: function(tween:FlxTween) {
                if (!rewatchButtonShown && rewatchButton != null) rewatchButton.visible = false;
            }
        });
    }
}

function updateRewatchHover(elapsed:Float):Void {
    if (rewatchButton == null || !rewatchButtonShown || !rewatchButton.visible) return;

    var hovering = isMouseOverSprite(rewatchButton);
    var targetScale = hovering ? (rewatchBaseScale * 1.12) : rewatchBaseScale;
    var lerpAmount = 1 - Math.exp(-12 * elapsed);

    rewatchButton.scale.x = FlxMath.lerp(rewatchButton.scale.x, targetScale, lerpAmount);
    rewatchButton.scale.y = FlxMath.lerp(rewatchButton.scale.y, targetScale, lerpAmount);
}

function syncFrameToCover():Void {
    if (coverFrame == null || coverSprites[curSelectedCustom] == null) return;
    var banner = coverSprites[curSelectedCustom];
    var bScale = coverBaseScales[curSelectedCustom];

    coverFrame.x = banner.x - ((coverFrame.width - banner.width) / 2);
    coverFrame.y = banner.y - ((coverFrame.height - banner.height) / 2);
    coverFrame.alpha = banner.alpha;

    var mult = banner.scale.x / bScale;
    coverFrame.scale.set(frameBaseScale * mult, frameBaseScale * mult);
}

function tweenSceneUp(up:Bool):Void {
    var targetVerityY = up ? verityDialogueY : verityNormalY;
    var targetCoverY = up ? coverDialogueY : coverNormalY;
    coverCenterY = targetCoverY;

    FlxTween.cancelTweensOf(verity);
    FlxTween.tween(verity, {y: targetVerityY}, 0.25, {ease: FlxEase.quadOut});

    var banner = coverSprites[curSelectedCustom];
    if (banner != null) {
        FlxTween.cancelTweensOf(banner);
        FlxTween.tween(banner, {y: targetCoverY}, 0.25, {ease: FlxEase.quadOut});
    }

    FlxTween.cancelTweensOf(arrowLeft);
    FlxTween.cancelTweensOf(arrowRight);
    FlxTween.tween(arrowLeft, {y: targetCoverY + 85}, 0.25, {ease: FlxEase.quadOut});
    FlxTween.tween(arrowRight, {y: targetCoverY + 85}, 0.25, {ease: FlxEase.quadOut});
}

function setupTouchControls() {
    camTouch = new FlxCamera();
    camTouch.bgColor = 0;
    FlxG.cameras.add(camTouch, false);

    btnLeft = createTouchButton(30, FlxG.height - 130, 100, 100, "<", 0xFF00AAFF);
    btnRight = createTouchButton(150, FlxG.height - 130, 100, 100, ">", 0xFF00AAFF);
    btnAccept = createTouchButton(FlxG.width - 130, FlxG.height - 130, 100, 100, "A", 0xFF00FF66);
    btnBack = createTouchButton(FlxG.width - 250, FlxG.height - 130, 100, 100, "B", 0xFFFF3355);
}

function createTouchButton(x:Float, y:Float, w:Int, h:Int, label:String, color:Int):FlxSprite {
    var btn = new FlxSprite(x, y).makeGraphic(w, h, color);
    btn.alpha = 0.45;
    btn.cameras = [camTouch];
    add(btn);

    var txt = new FlxText(x, y + (h * 0.2), w, label, 44);
    txt.setFormat(Paths.font("Minecraftia.ttf"), 44, 0xFFFFFFFF, "center");
    txt.alpha = 0.85;
    txt.cameras = [camTouch];
    add(txt);

    return btn;
}

function isButtonJustPressed(btn:FlxSprite):Bool {
    if (!isMobile || btn == null || !btn.visible) return false;
    if (FlxG.mouse.justPressed) {
        var pos = FlxG.mouse.getScreenPosition(camTouch);
        if (pos.x >= btn.x && pos.x <= btn.x + btn.width && pos.y >= btn.y && pos.y <= btn.y + btn.height) {
            btn.alpha = 0.85;
            FlxTween.cancelTweensOf(btn);
            FlxTween.tween(btn, {alpha: 0.45}, 0.15);
            return true;
        }
    }
    return false;
}

function setupDialoguePage(pageData:Dynamic) {
    targetText = pageData.text;
    
    var emocion = pageData.anim != null ? pageData.anim : 'happy';
    verity.animation.play(emocion);
    
    currentVoice = pageData.sound != null ? pageData.sound : 'verity2';
    textDelay = pageData.speed != null ? pageData.speed : 0.04;
    
    dialogueText.text = "";
    currentTextIndex = 0;
    textFinished = false;
    textTimer = 0;
    inputCooldown = 0.2;
}

function updateDiffText():Void {
    if (diffText == null) return;
    diffText.text = diffLabels[curDiff];
    diffText.color = (curDiff == 0) ? 0xFF55FF55 : 0xFFFF4444; // Verde = Fácil, Rojo = Difícil
}

function changeDiff(change:Int):Void {
    curDiff += change;
    if (curDiff < 0) curDiff = diffList.length - 1;
    if (curDiff >= diffList.length) curDiff = 0;

    updateDiffText();
    FlxG.sound.play(Paths.sound('menu/scroll'));

    // Pequeño rebote visual en texto y flecha correspondiente
    FlxTween.cancelTweensOf(diffText.scale);
    diffText.scale.set(1.15, 1.15);
    FlxTween.tween(diffText.scale, {x: 1, y: 1}, 0.15, {ease: FlxEase.backOut});

    if (change < 0 && diffArrowUp != null) {
        FlxTween.cancelTweensOf(diffArrowUp);
        diffArrowUp.y = coverCenterY + 277;
        FlxTween.tween(diffArrowUp, {y: coverCenterY + 287}, 0.15, {ease: FlxEase.backOut});
    } else if (change > 0 && diffArrowDown != null) {
        FlxTween.cancelTweensOf(diffArrowDown);
        diffArrowDown.y = coverCenterY + 359;
        FlxTween.tween(diffArrowDown, {y: coverCenterY + 349}, 0.15, {ease: FlxEase.backOut});
    }
}

// --- ANIMACIÓN DE SELECCIÓN Y AUDIO FINAL DE LA TIENDA ---
function confirmSongTransition() {
    if (isTransitioning) return;
    isTransitioning = true;
    isDialoguing = false;

    if (rewatchButton != null) {
        rewatchButton.visible = false;
        rewatchButton.active = false;
    }
    if (rewatchLabel != null) rewatchLabel.visible = false;

    FlxTween.cancelTweensOf(dialogueBox);
    FlxTween.cancelTweensOf(boxBorder);
    FlxTween.cancelTweensOf(dialogueText);
    dialogueBox.visible = false;
    boxBorder.visible = false;
    dialogueText.visible = false;

    arrowLeft.visible = false;
    arrowRight.visible = false;
    if (diffText != null) diffText.visible = false;
    if (diffArrowUp != null) diffArrowUp.visible = false;
    if (diffArrowDown != null) diffArrowDown.visible = false;

    coverCenterY = coverNormalY;
    FlxTween.cancelTweensOf(verity);
    verity.y = verityNormalY;

    var banner = coverSprites[curSelectedCustom];
    var bScale = coverBaseScales[curSelectedCustom];
    FlxTween.cancelTweensOf(banner);
    FlxTween.cancelTweensOf(banner.scale);
    banner.y = coverNormalY;

    FlxTween.cancelTweensOf(arrowLeft);
    FlxTween.cancelTweensOf(arrowRight);
    arrowLeft.y = coverNormalY + 85;
    arrowRight.y = coverNormalY + 85;

    if (FlxG.sound.music != null) {
        FlxG.sound.music.onComplete = null;
        FlxG.sound.music.stop();
    }
    FlxG.sound.playMusic(Paths.music(menuEndMusic), 1, false);

    verity.animation.play('idle');
    FlxTween.cancelTweensOf(verity.scale);
    verity.scale.set(0.85, 1.18);
    FlxTween.tween(verity.scale, {x: 1.05, y: 1.05}, 1.2, {ease: FlxEase.elasticOut});

    FlxG.camera.flash(0x55FFFFFF, 0.8);

    FlxTween.tween(banner.scale, {x: 1.35 * bScale, y: 1.35 * bScale}, 1.8, {ease: FlxEase.quadOut});

    var songData = customSongList[curSelectedCustom];
    haxe.Timer.delay(function() {
        FlxG.camera.fade(0xFF000000, 1.5, false, function() {
            PlayState.loadSong(songData.name, diffList[curDiff]);
            FlxG.switchState(new PlayState());
        });
    }, 900);
}

function update(elapsed:Float) {
    syncFrameToCover();

    if (isTransitioning) return;

    // Sacudir la caja de vez en cuando mientras dura la intro (con sonido aleatorio "box" o "box1")
    if (isPlayingIntro) {
        introShakeTimer -= elapsed;
        if (introShakeTimer <= 0) {
            introShakeTimer = FlxG.random.float(1.2, 2.5);

            var boxSound = FlxG.random.bool(50) ? 'box' : 'box1';
            FlxG.sound.play(Paths.sound('menu/' + boxSound), 0.7);

            FlxTween.cancelTweensOf(introBox);
            introBox.x = introBoxBaseX;
            introBox.y = introBoxBaseY;
            introBox.angle = 0;

            FlxTween.tween(introBox, {x: introBoxBaseX + 10, angle: 3}, 0.05, {
                type: FlxTween.PINGPONG,
                ease: FlxEase.quadInOut
            });
            FlxTween.tween(introBox, {angle: -3}, 0.05, {
                startDelay: 0.05,
                onComplete: function(t:FlxTween) {
                    if (isPlayingIntro && introBox != null) {
                        FlxTween.cancelTweensOf(introBox);
                        introBox.x = introBoxBaseX;
                        introBox.y = introBoxBaseY;
                        introBox.angle = 0;
                    }
                }
            });
        }
        return;
    }

    updateRewatchButton();
    updateRewatchHover(elapsed);

    if (isMobile) {
        btnLeft.visible = !isDialoguing;
        btnRight.visible = !isDialoguing;
        btnBack.visible = !isDialoguing;
    }

    arrowLeft.visible = !isDialoguing;
    arrowRight.visible = !isDialoguing;
    if (diffText != null) diffText.visible = !isDialoguing;
    if (diffArrowUp != null) diffArrowUp.visible = !isDialoguing;
    if (diffArrowDown != null) diffArrowDown.visible = !isDialoguing;

    var pressedAccept = controls.ACCEPT || isButtonJustPressed(btnAccept);
    var pressedBack = controls.BACK || isButtonJustPressed(btnBack);
    var pressedLeft = controls.LEFT_P || isButtonJustPressed(btnLeft);
    var pressedRight = controls.RIGHT_P || isButtonJustPressed(btnRight);

    if (!isDialoguing && FlxG.mouse.justPressed) {
        if (isMouseOverSprite(arrowLeft)) pressedLeft = true;
        if (isMouseOverSprite(arrowRight)) pressedRight = true;
    }

    // --- 1. LÓGICA DE DIÁLOGO ---
    if (isDialoguing) {
        if (!textFinished) {
            textTimer += elapsed;
            if (textTimer >= textDelay) {
                textTimer = 0;
                currentTextIndex++;
                dialogueText.text = targetText.substring(0, currentTextIndex);
                
                var currentChar = targetText.charAt(currentTextIndex - 1);
                if (currentChar != " " && currentChar != "\n") {
                    FlxG.sound.play(Paths.sound('menu/' + currentVoice), 0.3);
                }
                
                if (currentTextIndex >= targetText.length) {
                    textFinished = true;
                }
            }
        }

        if (inputCooldown > 0) {
            inputCooldown -= elapsed;
        } else if (pressedAccept) {
            FlxTween.cancelTweensOf(verity.scale);
            verity.scale.set(0.9, 1.1);
            FlxTween.tween(verity.scale, {x: 1, y: 1}, 0.2, {ease: FlxEase.elasticOut});

            if (!textFinished) {
                dialogueText.text = targetText;
                currentTextIndex = targetText.length;
                textFinished = true;
                inputCooldown = 0.15;
            } else {
                currentPage++;
                if (currentPage < dialoguePages.length) {
                    setupDialoguePage(dialoguePages[currentPage]);
                } else if (replayingDialogue) {
                    closeDialogueOnly();
                } else {
                    confirmSongTransition();
                }
            }
        }
        return; 
    }

    // --- 2. REPETIR DIÁLOGO AL HACER CLIC/TOCAR EL BOTÓN O PRESIONAR R ---
    var clickedRewatch = (rewatchButtonShown && FlxG.mouse.justPressed && isMouseOverSprite(rewatchButton));

    if (clickedRewatch || (canRewatchCurrentSong() && FlxG.keys.justPressed.R)) {
        FlxG.sound.play(Paths.sound('menu/confirm'));
        startDialogue(customSongList[curSelectedCustom].dialogue, true);
        return;
    }

    // --- 3. ATAJOS DE PRUEBA (Quitar antes de la build final) ---
    if (FlxG.keys.justPressed.F8) {
        FlxG.save.data.visitedVerityFreeplay = false;
        FlxG.save.data.seenDemoEndDialogue = false;
        FlxG.save.flush();
        FlxG.sound.play(Paths.sound('menu/confirm'));
        FlxG.switchState(new FreeplayState());
        return;
    }

    if (FlxG.keys.justPressed.SEVEN) {
        var songData = customSongList[curSelectedCustom];
        var entry = FunkinSave.getSongHighscore(songData.name, diffList[curDiff]);
        
        entry.score = 1000;
        FlxG.save.flush(); 
        
        FlxG.sound.play(Paths.sound('menu/confirm'));
        FlxG.switchState(new FreeplayState());
        return;
    }

    // --- 4. NAVEGACIÓN (Izquierda/Derecha = Canciones, Arriba/Abajo = Dificultad) ---
    var scrollDir = 0;

    if (pressedLeft) scrollDir = -1;
    if (pressedRight) scrollDir = 1;

    if (FlxG.mouse.wheel != 0) {
        scrollDir = FlxG.mouse.wheel > 0 ? -1 : 1;
    }

    if (scrollDir != 0) {
        FlxG.sound.play(Paths.sound('menu/scroll'));
        changeSelection(scrollDir);
    }

    if (controls.UP_P || controls.DOWN_P) {
        changeDiff(controls.UP_P ? -1 : 1);
    }

    if (!isDialoguing && FlxG.mouse.justPressed) {
        if (isMouseOverSprite(diffArrowUp)) changeDiff(-1);
        else if (isMouseOverSprite(diffArrowDown) || isMouseOverSprite(diffText)) changeDiff(1);
    }

    if (pressedBack) {
        if (FlxG.sound.music != null) FlxG.sound.music.onComplete = null;
        FlxG.sound.playMusic(Paths.music('freakyMenu'), 1, true);
        FlxG.sound.play(Paths.sound('menu/cancelMenu'));
        FlxG.switchState(new MainMenuState());
    }

    if (pressedAccept) {
        if (unlockedStatus[curSelectedCustom]) {
            var songData = customSongList[curSelectedCustom];
            var entryEasy = FunkinSave.getSongHighscore(songData.name, "easy");
            var entryHard = FunkinSave.getSongHighscore(songData.name, "hard");
            
            if (entryEasy.score <= 0 && entryHard.score <= 0) {
                startDialogue(songData.dialogue, false); 
            } else {
                confirmSongTransition();
            }
        } else {
            var songName = customSongList[curSelectedCustom].name;
            var isDemoSong = (songName == "Perkality" || songName == "For you someday");

            if (!isDemoSong) {
                lockedAttempts++;
            }

            if (!isDemoSong && lockedAttempts >= 3) {
                lockedAttempts = 0;
                var randomIndex = FlxG.random.int(0, lockedDialogues.length - 1);
                FlxG.sound.play(Paths.sound('menu/verity1'), 0.6);
                startDialogue(lockedDialogues[randomIndex], true);
            } else {
                FlxG.sound.play(Paths.sound('menu/cancelMenu'));
                
                verity.animation.play('uuhh');
                
                FlxTween.cancelTweensOf(verity.scale);
                verity.scale.set(1.3, 0.7);
                FlxTween.tween(verity.scale, {x: 1, y: 1}, 0.2, {ease: FlxEase.bounceOut});
                
                var selectedBanner = coverSprites[curSelectedCustom];
                FlxTween.cancelTweensOf(selectedBanner);
                FlxTween.tween(selectedBanner, {x: selectedBanner.x + 15}, 0.05, {type: FlxTween.PINGPONG, ease: FlxEase.quadInOut});
                
                haxe.Timer.delay(function() {
                    changeSelection(0); 
                }, 200);
            }
        }
    }
}

function startDialogue(paginas:Array<Dynamic>, isReplay:Bool) {
    isDialoguing = true;
    replayingDialogue = isReplay;
    dialoguePages = paginas;
    currentPage = 0;
    
    updateRewatchButton();
    setupDialoguePage(dialoguePages[currentPage]);

    tweenSceneUp(true);

    FlxTween.cancelTweensOf(dialogueBox);
    FlxTween.cancelTweensOf(dialogueText);
    FlxTween.cancelTweensOf(boxBorder);

    dialogueBox.visible = true;
    dialogueText.visible = true;
    boxBorder.visible = !hasCustomBoxAsset;

    dialogueBox.y = boxTargetY + 120;
    dialogueBox.alpha = 0;
    FlxTween.tween(dialogueBox, {y: boxTargetY, alpha: hasCustomBoxAsset ? 1 : 0.8}, 0.28, {
        ease: FlxEase.backOut,
        startDelay: 0.12
    });

    dialogueText.y = textTargetY + 120;
    dialogueText.alpha = 0;
    FlxTween.tween(dialogueText, {y: textTargetY, alpha: 1}, 0.28, {
        ease: FlxEase.backOut,
        startDelay: 0.12
    });

    if (!hasCustomBoxAsset) {
        boxBorder.y = boxTargetY - 4 + 120;
        boxBorder.alpha = 0;
        FlxTween.tween(boxBorder, {y: boxTargetY - 4, alpha: 1}, 0.28, {
            ease: FlxEase.backOut,
            startDelay: 0.12
        });
    }

    FlxTween.cancelTweensOf(verity.scale);
    verity.scale.set(0.8, 1.2);
    FlxTween.tween(verity.scale, {x: 1, y: 1}, 0.4, {ease: FlxEase.elasticOut});
}

function closeDialogueOnly() {
    isDialoguing = false;
    replayingDialogue = false;
    verity.animation.play('idle');
    updateRewatchButton();

    FlxTween.cancelTweensOf(dialogueBox);
    FlxTween.cancelTweensOf(dialogueText);
    FlxTween.cancelTweensOf(boxBorder);

    FlxTween.tween(dialogueBox, {y: boxTargetY + 100, alpha: 0}, 0.2, {
        ease: FlxEase.quadIn,
        onComplete: function(t:FlxTween) {
            if (!isDialoguing) {
                dialogueBox.visible = false;
                dialogueText.visible = false;
                boxBorder.visible = false;
            }
        }
    });
    FlxTween.tween(dialogueText, {y: textTargetY + 100, alpha: 0}, 0.2, {ease: FlxEase.quadIn});
    if (!hasCustomBoxAsset) {
        FlxTween.tween(boxBorder, {y: boxTargetY - 4 + 100, alpha: 0}, 0.2, {ease: FlxEase.quadIn});
    }

    tweenSceneUp(false);
}

function changeSelection(change:Int) {
    var prevIndex = curSelectedCustom;

    if (change != 0) lockedAttempts = 0;

    curSelectedCustom += change;
    if (curSelectedCustom < 0) curSelectedCustom = customSongList.length - 1;
    if (curSelectedCustom >= customSongList.length) curSelectedCustom = 0;

    if (verity.animation.curAnim != null && verity.animation.curAnim.name != 'idle') {
        verity.animation.play('idle');
    }

    if (change < 0) {
        FlxTween.cancelTweensOf(arrowLeft);
        arrowLeft.x = coverCenterX - 112;
        FlxTween.tween(arrowLeft, {x: coverCenterX - 95}, 0.2, {ease: FlxEase.backOut});
    } else if (change > 0) {
        FlxTween.cancelTweensOf(arrowRight);
        arrowRight.x = coverCenterX + 292;
        FlxTween.tween(arrowRight, {x: coverCenterX + 275}, 0.2, {ease: FlxEase.backOut});
    }

    for (i in 0...coverSprites.length) {
        var spr = coverSprites[i];
        FlxTween.cancelTweensOf(spr);
        FlxTween.cancelTweensOf(spr.scale);

        if (i != curSelectedCustom && !(change != 0 && i == prevIndex)) {
            spr.visible = false;
        }
    }

    if (change != 0 && prevIndex != curSelectedCustom) {
        var oldBanner = coverSprites[prevIndex];
        oldBanner.visible = true;
        var exitX = coverCenterX - (change * 90);
        FlxTween.tween(oldBanner, {x: exitX, alpha: 0}, 0.16, {
            ease: FlxEase.quadIn,
            onComplete: function(t:FlxTween) {
                if (prevIndex != curSelectedCustom) oldBanner.visible = false;
            }
        });
    }

    var newBanner = coverSprites[curSelectedCustom];
    var bScale = coverBaseScales[curSelectedCustom];
    newBanner.visible = true;
    newBanner.y = coverCenterY;
    newBanner.scale.set(1.1 * bScale, 1.1 * bScale);

    if (change != 0) {
        newBanner.x = coverCenterX + (change * 90);
        newBanner.alpha = 0;
        FlxTween.tween(newBanner, {x: coverCenterX, alpha: 1.0}, 0.22, {ease: FlxEase.backOut});
    } else {
        newBanner.x = coverCenterX;
        newBanner.alpha = 1.0;
    }
}