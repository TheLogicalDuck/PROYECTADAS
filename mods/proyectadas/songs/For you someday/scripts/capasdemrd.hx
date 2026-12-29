var dadOnTop:Bool = false;

function stepHit(curStep:Int) {
    if (curStep == 1607 && !dadOnTop) {
        moveDadAboveBF();
    }
    
//    if (curStep == 2040 && dadOnTop) {
//        moveDadBehindBF();
//    }
}

function moveDadAboveBF() {
    var bfIndex = members.indexOf(boyfriend);
    if (bfIndex != -1 && dad != null) {
        remove(dad, true);
        insert(bfIndex + 1, dad);
        dad.alpha = 0.4; // Opacidad al 30%
        dadOnTop = true;
    }
}

function moveDadBehindBF() {
    var bfIndex = members.indexOf(boyfriend);
    if (bfIndex != -1 && dad != null) {
        remove(dad, true);
        insert(bfIndex, dad);
        dad.alpha = 1; // Regresa a opacidad 100%
        dadOnTop = false;
    }
}