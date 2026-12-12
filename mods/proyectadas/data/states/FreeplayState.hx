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
        {text: "Oh!", anim: "uuhh", sound: "verity1", speed: 0.02}, 
        {text: "Hola jugador!", anim: "happy", sound: "verity1"},
        {text: "Umm...", anim: "shy", speed: 0.08},
        {text: "Aun se siguen haciendo pruebas de dialogos y de código...", anim: "happy"},
        {text: "Así que espero que te guste esta -pequeña- demostración", anim: "blush"}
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

var curSelectedCustom:Int = 0;
var customBG:FlxSprite;
var verity:FlxSprite;

var coverSprites:Array<FlxSprite> = [];
var coverBaseScales:Array<Float> = [];

// FlECHITAS MÁGICAS DE LOS LADOS
var arrowLeft:FlxText;
var arrowRight:FlxText;
var coverCenterX:Float = 760;
var coverCenterY:Float = 215;

var dialogueBox:FlxSprite;
var boxBorder:FlxSprite;
var dialogueText:FlxText;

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

function postCreate() {
    disableAutoUpdate = true;

    #if (android || mobile)
    isMobile = true;
    #end

    FlxG.camera.follow(null);
    FlxG.camera.scroll.set(0, 0);

    // Freepay
    if (FlxG.save.data.visitedVerityFreeplay != true) {
        FlxG.save.data.visitedVerityFreeplay = true;
        FlxG.save.flush();

        FlxG.sound.playMusic(Paths.music('freeplay-intro'), 1, false);
        
        if (FlxG.sound.music != null) {
            FlxG.sound.music.onComplete = function() {
                FlxG.sound.playMusic(Paths.music('freeplay'), 1, true);
                if (FlxG.sound.music != null) FlxG.sound.music.onComplete = null;
            };
        }
    } else {
        FlxG.sound.playMusic(Paths.music('freeplay'), 1, true);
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

    // Las imágenes del diablazo
    for (i in 0...customSongList.length) {
        var isUnlocked = true;
        if (i > 0) {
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
        banner.visible = false; // Solo se muestra la seleccionada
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

    // 4. Verity
    verity = new FlxSprite(30, 140); 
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

    // 5. Botón de repetir diálogo
    createRewatchButton();

    // 6. Caja de diálogo
    boxBorder = new FlxSprite(36, 496).makeGraphic(1208, 188, 0xFFFFFFFF);
    boxBorder.visible = false;
    add(boxBorder);

    dialogueBox = new FlxSprite(40, 500).makeGraphic(1200, 180, 0xFF000000);
    dialogueBox.alpha = 0.8;
    dialogueBox.visible = false;
    add(dialogueBox);

    dialogueText = new FlxText(60, 520, 1160, "", 40);
    dialogueText.setFormat(Paths.font("Minecraftia.ttf"), 40, 0xFFFFFFFF, "left");
    dialogueText.visible = false;
    add(dialogueText);

    // 7. Controles táctiles horizontales (Solo en Android)
    if (isMobile) {
        setupTouchControls();
    }
    
    changeSelection(0);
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
        rewatchButton.makeGraphic(135, 52, 0xFF111111);
        rewatchBaseScale = 1.0;
    }

    rewatchButton.antialiasing = true;
    rewatchButton.scale.set(rewatchBaseScale, rewatchBaseScale);
    rewatchButton.updateHitbox();

    rewatchButton.x = 415;
    rewatchButton.y = 260;
    rewatchButton.alpha = 0;
    rewatchButton.visible = false;
    rewatchButton.active = false;
    add(rewatchButton);

    if (!hasCustomChatAsset) {
        rewatchLabel = new FlxText(rewatchButton.x, rewatchButton.y + 10, rewatchButton.width, "[R] Chat", 22);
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
    var entry = FunkinSave.getSongHighscore(songData.name, songData.diff);
    return entry.score > 0;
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

function closeDialogueOnly() {
    isDialoguing = false;
    replayingDialogue = false;
    dialogueBox.visible = false;
    boxBorder.visible = false;
    dialogueText.visible = false;
    verity.animation.play('idle');
    updateRewatchButton();
}

// --- ANIMACIÓN DE SELECCIÓN Y AUDIO FINAL DE LA TIENDA ---
function confirmSongTransition() {
    if (isTransitioning) return;
    isTransitioning = true;

    if (rewatchButton != null) {
        rewatchButton.visible = false;
        rewatchButton.active = false;
    }
    if (rewatchLabel != null) rewatchLabel.visible = false;
    dialogueBox.visible = false;
    boxBorder.visible = false;
    dialogueText.visible = false;
    arrowLeft.visible = false;
    arrowRight.visible = false;

    if (FlxG.sound.music != null) {
        FlxG.sound.music.onComplete = null;
        FlxG.sound.music.stop();
    }
    FlxG.sound.playMusic(Paths.music('freeplay-end'), 1, false);

    verity.animation.play('idle');
    FlxTween.cancelTweensOf(verity.scale);
    verity.scale.set(0.85, 1.18);
    FlxTween.tween(verity.scale, {x: 1.05, y: 1.05}, 1.2, {ease: FlxEase.elasticOut});

    FlxG.camera.flash(0x55FFFFFF, 0.8);

    var banner = coverSprites[curSelectedCustom];
    var bScale = coverBaseScales[curSelectedCustom];
    FlxTween.cancelTweensOf(banner);
    FlxTween.cancelTweensOf(banner.scale);
    FlxTween.tween(banner.scale, {x: 1.35 * bScale, y: 1.35 * bScale}, 1.8, {ease: FlxEase.quadOut});

    var songData = customSongList[curSelectedCustom];
    haxe.Timer.delay(function() {
        FlxG.camera.fade(0xFF000000, 1.5, false, function() {
            PlayState.loadSong(songData.name, songData.diff);
            FlxG.switchState(new PlayState());
        });
    }, 900);
}

function update(elapsed:Float) {
    if (isTransitioning) return;

    updateRewatchButton();
    updateRewatchHover(elapsed);

    if (isMobile) {
        btnLeft.visible = !isDialoguing;
        btnRight.visible = !isDialoguing;
        btnBack.visible = !isDialoguing;
    }

    // Ocultar flechas laterales si está abierto el diálogo
    arrowLeft.visible = !isDialoguing;
    arrowRight.visible = !isDialoguing;

    var pressedAccept = controls.ACCEPT || isButtonJustPressed(btnAccept);
    var pressedBack = controls.BACK || isButtonJustPressed(btnBack);
    var pressedLeft = controls.LEFT_P || isButtonJustPressed(btnLeft);
    var pressedRight = controls.RIGHT_P || isButtonJustPressed(btnRight);

    // También permitir hacer clic/tocar directamente las flechas < y > junto a la portada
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

    // --- 3. NAVEGACIÓN HORIZONTAL (UNA PORTADA A LA VEZ) ---
    if (FlxG.keys.justPressed.SEVEN) {
        var songData = customSongList[curSelectedCustom];
        var entry = FunkinSave.getSongHighscore(songData.name, songData.diff);
        
        entry.score = 1000;
        FlxG.save.flush(); 
        
        FlxG.sound.play(Paths.sound('menu/confirm'));
        FlxG.switchState(new FreeplayState());
        return;
    }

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

    if (pressedBack) {
        if (FlxG.sound.music != null) FlxG.sound.music.onComplete = null;
        FlxG.sound.playMusic(Paths.music('freakyMenu'), 1, true);
        FlxG.sound.play(Paths.sound('menu/cancelMenu'));
        FlxG.switchState(new MainMenuState());
    }

    if (pressedAccept) {
        if (unlockedStatus[curSelectedCustom]) {
            var songData = customSongList[curSelectedCustom];
            var entry = FunkinSave.getSongHighscore(songData.name, songData.diff);
            
            if (entry.score <= 0) {
                startDialogue(songData.dialogue, false); 
            } else {
                confirmSongTransition();
            }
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

function startDialogue(paginas:Array<Dynamic>, isReplay:Bool) {
    isDialoguing = true;
    replayingDialogue = isReplay;
    dialoguePages = paginas;
    currentPage = 0;
    
    updateRewatchButton();
    setupDialoguePage(dialoguePages[currentPage]);

    dialogueBox.visible = true;
    boxBorder.visible = true;
    dialogueText.visible = true;

    FlxTween.cancelTweensOf(verity.scale);
    verity.scale.set(0.8, 1.2);
    FlxTween.tween(verity.scale, {x: 1, y: 1}, 0.4, {ease: FlxEase.elasticOut});
}

function changeSelection(change:Int) {
    var prevIndex = curSelectedCustom;

    curSelectedCustom += change;
    if (curSelectedCustom < 0) curSelectedCustom = customSongList.length - 1;
    if (curSelectedCustom >= customSongList.length) curSelectedCustom = 0;

    if (verity.animation.curAnim != null && verity.animation.curAnim.name != 'idle') {
        verity.animation.play('idle');
    }

    // Animar la flecha presionada para dar feedback visual
    if (change < 0) {
        FlxTween.cancelTweensOf(arrowLeft);
        arrowLeft.x = coverCenterX - 112;
        FlxTween.tween(arrowLeft, {x: coverCenterX - 95}, 0.2, {ease: FlxEase.backOut});
    } else if (change > 0) {
        FlxTween.cancelTweensOf(arrowRight);
        arrowRight.x = coverCenterX + 292;
        FlxTween.tween(arrowRight, {x: coverCenterX + 275}, 0.2, {ease: FlxEase.backOut});
    }

    // Ocultar todas las portadas excepto la anterior (si hay animación de salida) y la nueva
    for (i in 0...coverSprites.length) {
        var spr = coverSprites[i];
        FlxTween.cancelTweensOf(spr);
        FlxTween.cancelTweensOf(spr.scale);

        if (i != curSelectedCustom && !(change != 0 && i == prevIndex)) {
            spr.visible = false;
        }
    }

    // Si hubo cambio, deslizar la portada anterior hacia afuera y desvanecerla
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

    // Entrar la nueva portada desde el lado opuesto al desplazamiento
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