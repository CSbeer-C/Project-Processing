//Grid 
final int COLS = 10;
final int ROWS = 20;
final int CELL = 36;  

//Layout
final int BOARD_X = 55;
final int BOARD_Y = 45;
final int SIDE_X  = BOARD_X + COLS * CELL + 30;  

int dropInterval;
int lastDrop;

//Colours
color[] COLORS = {
  color(20, 20, 30),       //
  color(  0, 220, 230),    //I  
  color(240, 200,   0),    //O  
  color(160,  60, 210),    //T  
  color( 50, 200,  80),    //S  
  color(220,  50,  50),    //Z 
  color( 30, 100, 220),    //J  
  color(230, 130,  20)     //L  
};

//Shapes
int[][][][] SHAPES = {
  // I
  {
    {{0,0,0,0},{1,1,1,1},{0,0,0,0},{0,0,0,0}},
    {{0,0,1,0},{0,0,1,0},{0,0,1,0},{0,0,1,0}},
    {{0,0,0,0},{0,0,0,0},{1,1,1,1},{0,0,0,0}},
    {{0,1,0,0},{0,1,0,0},{0,1,0,0},{0,1,0,0}}
  },
  // O
  {
    {{0,1,1,0},{0,1,1,0},{0,0,0,0},{0,0,0,0}},
    {{0,1,1,0},{0,1,1,0},{0,0,0,0},{0,0,0,0}},
    {{0,1,1,0},{0,1,1,0},{0,0,0,0},{0,0,0,0}},
    {{0,1,1,0},{0,1,1,0},{0,0,0,0},{0,0,0,0}}
  },
  // T
  {
    {{0,1,0,0},{1,1,1,0},{0,0,0,0},{0,0,0,0}},
    {{0,1,0,0},{0,1,1,0},{0,1,0,0},{0,0,0,0}},
    {{0,0,0,0},{1,1,1,0},{0,1,0,0},{0,0,0,0}},
    {{0,1,0,0},{1,1,0,0},{0,1,0,0},{0,0,0,0}}
  },
  // S
  {
    {{0,1,1,0},{1,1,0,0},{0,0,0,0},{0,0,0,0}},
    {{0,1,0,0},{0,1,1,0},{0,0,1,0},{0,0,0,0}},
    {{0,0,0,0},{0,1,1,0},{1,1,0,0},{0,0,0,0}},
    {{1,0,0,0},{1,1,0,0},{0,1,0,0},{0,0,0,0}}
  },
  // Z
  {
    {{1,1,0,0},{0,1,1,0},{0,0,0,0},{0,0,0,0}},
    {{0,0,1,0},{0,1,1,0},{0,1,0,0},{0,0,0,0}},
    {{0,0,0,0},{1,1,0,0},{0,1,1,0},{0,0,0,0}},
    {{0,1,0,0},{1,1,0,0},{1,0,0,0},{0,0,0,0}}
  },
  // J
  {
    {{1,0,0,0},{1,1,1,0},{0,0,0,0},{0,0,0,0}},
    {{0,1,1,0},{0,1,0,0},{0,1,0,0},{0,0,0,0}},
    {{0,0,0,0},{1,1,1,0},{0,0,1,0},{0,0,0,0}},
    {{0,1,0,0},{0,1,0,0},{1,1,0,0},{0,0,0,0}}
  },
  // L
  {
    {{0,0,1,0},{1,1,1,0},{0,0,0,0},{0,0,0,0}},
    {{0,1,0,0},{0,1,0,0},{0,1,1,0},{0,0,0,0}},
    {{0,0,0,0},{1,1,1,0},{1,0,0,0},{0,0,0,0}},
    {{1,1,0,0},{0,1,0,0},{0,1,0,0},{0,0,0,0}}
  }
};

//Board
int[][] board = new int[ROWS][COLS];

//Current Piece
int pieceType, pieceRot, pieceX, pieceY;
int nextType;

// Game State 
int score, lines, level;
boolean gameOver, paused;

// Flash effect
int   flashTimer = 0;
int[] flashRows  = {};

void setup() {
  size(610, 810);
  textFont(createFont("Courier New", 14, true));
  resetGame();
}

void resetGame() {
  board        = new int[ROWS][COLS];
  score        = 0;
  lines        = 0;
  level        = 1;
  gameOver     = false;
  paused       = false;
  flashTimer   = 0;
  flashRows    = new int[0];
  nextType     = (int) random(1, 8);
  spawnPiece();
  dropInterval = 800;
  lastDrop     = millis();
}

void draw() {
  background(12, 12, 20);

  if (!gameOver && !paused && flashTimer <= 0) {
    if (millis() - lastDrop >= dropInterval) {
      if (!movePiece(0, 1)) lockPiece();
      lastDrop = millis();
    }
  }

  if (flashTimer > 0) flashTimer--;
  if (flashTimer == 0 && flashRows.length > 0) removeFlashRows();

  drawBoard();
  drawCurrentPiece();
  drawGhost();
  drawSidebar();
  drawBorder();

  if (paused && !gameOver) drawOverlay("PAUSED",    "Press P to Resume");
  if (gameOver)            drawOverlay("GAME OVER", "Press R to Restart   Score: " + score);
}

//Drawing
void drawBoard() {
  for (int r = 0; r < ROWS; r++) {
    for (int c = 0; c < COLS; c++) {
      int   t = board[r][c];
      float x = BOARD_X + c * CELL;
      float y = BOARD_Y + r * CELL;

      if (t == 0) {
        noFill();
        stroke(30, 30, 48);
        strokeWeight(1);
        rect(x, y, CELL, CELL);

      } else if (t == -1) {
        float alpha = 255.0 * (flashTimer / 12.0);
        drawCell(x, y, color(255, 255, 255, (int) alpha));

      } else {
        drawCell(x, y, COLORS[t]);
      }
    }
  }
}

void drawCurrentPiece() {
  if (gameOver || flashTimer > 0) return;
  forEachBlock(pieceType, pieceRot, pieceX, pieceY, (r, c) -> {
    if (r >= 0)
      drawCell(BOARD_X + c * CELL, BOARD_Y + r * CELL, COLORS[pieceType]);
  });
}

void drawGhost() {
  if (gameOver || flashTimer > 0) return;
  int ghostY = pieceY;
  while (!collides(pieceType, pieceRot, pieceX, ghostY + 1)) ghostY++;
  if (ghostY == pieceY) return;

  forEachBlock(pieceType, pieceRot, pieceX, ghostY, (r, c) -> {
    if (r >= 0) {
      float x = BOARD_X + c * CELL;
      float y = BOARD_Y + r * CELL;
      noFill();
      stroke(red(COLORS[pieceType]), green(COLORS[pieceType]), blue(COLORS[pieceType]), 90);
      strokeWeight(2);
      rect(x + 2, y + 2, CELL - 4, CELL - 4, 3);
    }
  });
}

void drawCell(float x, float y, color col) {
  fill(col);
  noStroke();
  rect(x + 1, y + 1, CELL - 2, CELL - 2, 4);
  fill(255, 255, 255, 70);
  rect(x + 3, y + 3, CELL - 7, 5, 2);
  rect(x + 3, y + 3, 5, CELL - 7, 2);
  fill(0, 0, 0, 90);
  rect(x + 4, y + CELL - 6, CELL - 7, 4, 1);
  rect(x + CELL - 6, y + 4, 4, CELL - 7, 1);
}

void drawBorder() {
  noFill();
  stroke(70, 110, 200);
  strokeWeight(2);
  rect(BOARD_X - 3, BOARD_Y - 3, COLS * CELL + 6, ROWS * CELL + 6, 5);
}

void drawSidebar() {
  float sx = SIDE_X;

  fill(160, 190, 255);
  textSize(13);
  textAlign(LEFT);
  text("NEXT", sx, BOARD_Y + 18);

  noFill();
  stroke(55, 80, 150);
  strokeWeight(1);
  rect(sx, BOARD_Y + 26, 4 * CELL, 4 * CELL, 4);

  forEachBlock(nextType, 0, 0, 0, (r, c) -> {
    drawCell(sx + c * CELL, BOARD_Y + 26 + r * CELL, COLORS[nextType]);
  });

  float infoY = BOARD_Y + 26 + 4 * CELL + 36;
  sideLabel(sx, infoY,       "SCORE", str(score));
  sideLabel(sx, infoY + 80,  "LINES", str(lines));
  sideLabel(sx, infoY + 160, "LEVEL", str(level));

  float ctrlY = infoY + 260;
  fill(90, 115, 175);
  textSize(11);
  text("← →   Move",       sx, ctrlY);
  text("↑      Rotate",     sx, ctrlY + 20);
  text("↓      Soft Drop",  sx, ctrlY + 40);
  text("Space  Hard Drop",  sx, ctrlY + 60);
  text("P      Pause",      sx, ctrlY + 80);
  text("R      Restart",    sx, ctrlY + 100);
}

void sideLabel(float x, float y, String lbl, String val) {
  fill(90, 115, 175);
  textSize(12);
  textAlign(LEFT);
  text(lbl, x, y);
  fill(235, 240, 255);
  textSize(22);
  text(val, x, y + 30);
}

void drawOverlay(String title, String sub) {
  fill(0, 0, 0, 175);
  noStroke();
  rect(BOARD_X - 3, BOARD_Y - 3, COLS * CELL + 6, ROWS * CELL + 6, 5);

  fill(255, 215, 60);
  textSize(30);
  textAlign(CENTER);
  text(title, BOARD_X + (COLS * CELL) / 2.0, BOARD_Y + (ROWS * CELL) / 2.0 - 18);

  fill(200, 200, 225);
  textSize(13);
  text(sub, BOARD_X + (COLS * CELL) / 2.0, BOARD_Y + (ROWS * CELL) / 2.0 + 18);

  textAlign(LEFT);
}

void spawnPiece() {
  pieceType = nextType;
  nextType  = (int) random(1, 8);
  pieceRot  = 0;
  pieceX    = COLS / 2 - 2;
  pieceY    = 0;
  if (collides(pieceType, pieceRot, pieceX, pieceY)) gameOver = true;
  lastDrop = millis();
}

boolean movePiece(int dx, int dy) {
  if (!collides(pieceType, pieceRot, pieceX + dx, pieceY + dy)) {
    pieceX += dx;
    pieceY += dy;
    return true;
  }
  return false;
}

void rotatePiece() {
  int newRot = (pieceRot + 1) % 4;
  int[] kicks = {0, 1, -1, 2, -2};
  for (int k : kicks) {
    if (!collides(pieceType, newRot, pieceX + k, pieceY)) {
      pieceRot = newRot;
      pieceX  += k;
      return;
    }
  }
}

void hardDrop() {
  while (movePiece(0, 1)) score += 2;
  lockPiece();
}

void lockPiece() {
  forEachBlock(pieceType, pieceRot, pieceX, pieceY, (r, c) -> {
    if (r >= 0 && r < ROWS && c >= 0 && c < COLS)
      board[r][c] = pieceType;
  });
  checkLines();
  spawnPiece();
}

void checkLines() {
  int[] full = new int[0];
  for (int r = ROWS - 1; r >= 0; r--) {
    boolean complete = true;
    for (int c = 0; c < COLS; c++) {
      if (board[r][c] == 0) { complete = false; break; }
    }
    if (complete) full = append(full, r);
  }
  if (full.length == 0) return;

  flashRows  = full;
  flashTimer = 12;

  // Mark cleared rows 
  for (int fr : flashRows)
    for (int c = 0; c < COLS; c++) board[fr][c] = -1;
}

void removeFlashRows() {
  flashRows = sort(flashRows);
  for (int i = flashRows.length - 1; i >= 0; i--) {
    int fr = flashRows[i];
    for (int r = fr; r > 0; r--)
      board[r] = board[r - 1].clone();
    board[0] = new int[COLS];
  }
  int cleared = flashRows.length;
  lines += cleared;
  int[] pts = {0, 100, 300, 500, 800};
  score += pts[min(cleared, 4)] * level;
  level  = lines / 10 + 1;
  dropInterval = max(100, 800 - (level - 1) * 70);
  flashRows = new int[0];
}

boolean collides(int type, int rot, int tx, int ty) {
  int[][] shape = SHAPES[type - 1][rot];
  for (int r = 0; r < 4; r++) {
    for (int c = 0; c < 4; c++) {
      if (shape[r][c] == 0) continue;
      int nr = ty + r, nc = tx + c;
      if (nc < 0 || nc >= COLS || nr >= ROWS) return true;
      // sentinel -1 != 0  →  treated as occupied (correct)
      if (nr >= 0 && board[nr][nc] != 0) return true;
    }
  }
  return false;
}

interface BlockVisitor { void visit(int row, int col); }

void forEachBlock(int type, int rot, int tx, int ty, BlockVisitor v) {
  int[][] shape = SHAPES[type - 1][rot];
  for (int r = 0; r < 4; r++)
    for (int c = 0; c < 4; c++)
      if (shape[r][c] != 0) v.visit(ty + r, tx + c);
}

void keyPressed() {
  if (key == 'r' || key == 'R') { resetGame(); return; }
  if (gameOver) return;
  if (key == 'p' || key == 'P') { paused = !paused; return; }
  if (paused) return;

  if (keyCode == LEFT)  movePiece(-1, 0);
  if (keyCode == RIGHT) movePiece( 1, 0);
  if (keyCode == DOWN)  { if (movePiece(0, 1)) score++; lastDrop = millis(); }
  if (keyCode == UP)    rotatePiece();
  if (key == ' ')       hardDrop();
}
