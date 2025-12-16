// Survival Shooter Game - WASD movement, mouse aiming, click to shoot
// Win condition: Reach stage 5

int gameState = 0; // 0 = menu, 1 = playing, 2 = gameOver, 3 = victory

Player player;
ArrayList<Zombie> zombies;
ArrayList<Bullet> bullets;
ArrayList<ZombieBullet> zombieBullets;
ArrayList<Obstacle> obstacles;
ArrayList<PowerUp> powerUps;
int stage = 1;
int zombiesKilled = 0;
int zombiesPerStage = 5;
int health = 100;
int score = 0;

// Button class for menu
class Button {
  float x, y, w, h;
  String text;
  color buttonColor;
  
  Button(float x, float y, float w, float h, String text, color col) {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    this.text = text;
    this.buttonColor = col;
  }
  
  void display() {
    fill(buttonColor);
    rect(x, y, w, h);
    fill(255);
    textSize(24);
    textAlign(CENTER, CENTER);
    text(text, x + w/2, y + h/2);
    textAlign(LEFT);
  }
  
  boolean isClicked(float mouseX, float mouseY) {
    return mouseX > x && mouseX < x + w && mouseY > y && mouseY < y + h;
  }
}

// Key states
boolean wPressed = false, aPressed = false, sPressed = false, dPressed = false, spacePressed = false;

void settings() {
  size(1000, 700);
}

void setup() {
  player = new Player(width/2, height - 50);
  zombies = new ArrayList<Zombie>();
  bullets = new ArrayList<Bullet>();
  zombieBullets = new ArrayList<ZombieBullet>();
  obstacles = new ArrayList<Obstacle>();
  powerUps = new ArrayList<PowerUp>();
  gameState = 0; // Start at menu
}

void draw() {
  background(40, 40, 50);
  
  if (gameState == 0) {
    displayMenu();
  } else if (gameState == 1) {
    playGame();
  } else if (gameState == 2) {
    displayGameOverScreen();
  } else if (gameState == 3) {
    displayWinScreen();
  }
}

void playGame() {
  
  // Display and check obstacles
  for (Obstacle obs : obstacles) {
    obs.display();
  }
  
  // Update and display player
  player.handleInput(wPressed, aPressed, sPressed, dPressed, obstacles);
  player.display();
  player.update();
  
  // Update and display bullets
  for (int i = bullets.size() - 1; i >= 0; i--) {
    Bullet b = bullets.get(i);
    b.update();
    b.display();
    
    // Check collision with obstacles
    boolean hitObstacle = false;
    for (Obstacle obs : obstacles) {
      if (obs.collidesWith(b.x, b.y)) {
        hitObstacle = true;
        break;
      }
    }
    
    // Remove bullets that went off screen or hit obstacles
    if (b.isOffScreen() || hitObstacle) {
      bullets.remove(i);
    }
  }
  
  // Update and display zombies
  for (int i = zombies.size() - 1; i >= 0; i--) {
    Zombie z = zombies.get(i);
    z.update(player.x, player.y);
    z.display();
    
    // Check collision with bullets
    for (int j = bullets.size() - 1; j >= 0; j--) {
      Bullet b = bullets.get(j);
      if (z.collidesWith(b.x, b.y)) {
        z.health -= 25;
        bullets.remove(j);
        break;
      }
    }
    
    // Remove dead zombies
    if (z.health <= 0) {
      zombies.remove(i);
      zombiesKilled++;
      score += 10;
      
      // Only strong zombies drop power-ups
      if (z instanceof StrongZombie) {
        powerUps.add(new PowerUp(z.x, z.y));
      }
    }
    
    // Check collision with player
    if (z.collidesWith(player.x, player.y)) {
      health -= 0.5;
      if (health <= 0) {
        gameState = 2; // Game Over
      }
    }
  }
  
  // Update and display power-ups
  for (int i = powerUps.size() - 1; i >= 0; i--) {
    PowerUp p = powerUps.get(i);
    p.display();
    
    // Check collision with player
    if (p.collidesWith(player.x, player.y)) {
      player.activateInvisibility();
      powerUps.remove(i);
    }
  }
  
  // Update and display zombie bullets
  for (int i = zombieBullets.size() - 1; i >= 0; i--) {
    ZombieBullet zb = zombieBullets.get(i);
    zb.update();
    zb.display();
    
    // Check collision with player
    if (!player.invisibilityActive && dist(zb.x, zb.y, player.x, player.y) < player.size + zb.size) {
      health -= 5;
      zombieBullets.remove(i);
      if (health <= 0) {
        gameState = 2; // Game Over
      }
      continue;
    }
    
    // Remove bullets that went off screen
    if (zb.isOffScreen()) {
      zombieBullets.remove(i);
    }
  }
  
  // Spawn next stage when all zombies are defeated
  if (zombies.size() == 0 && stage < 5) {
    stage++;
    zombiesPerStage += 3;
    spawnZombies();
  } else if (zombies.size() == 0 && stage == 5) {
    gameState = 3; // Victory
    // Reset for potential replay
    stage = 1;
    health = 100;
    zombiesPerStage = 5;
    powerUps.clear();
  }
  
  // Display HUD
  displayHUD();
}

void spawnZombies() {
  for (int i = 0; i < zombiesPerStage; i++) {
    float x = random(width);
    float y = random(-200, -50);
    
    float rand = random(100);
    // 20% chance to spawn a strong zombie
    if (rand < 20) {
      zombies.add(new StrongZombie(x, y));
    }
    // 15% chance to spawn a shooting zombie
    else if (rand < 35) {
      zombies.add(new ShootingZombie(x, y));
    }
    // Otherwise spawn regular zombie
    else {
      zombies.add(new Zombie(x, y));
    }
  }
}

void spawnObstacles() {
  obstacles.clear();
  // Create obstacles in specific positions
  obstacles.add(new Obstacle(150, 200, 80, 40));
  obstacles.add(new Obstacle(850, 250, 80, 40));
  obstacles.add(new Obstacle(500, 400, 100, 50));
  obstacles.add(new Obstacle(300, 550, 70, 35));
  obstacles.add(new Obstacle(700, 550, 70, 35));
}


void displayMenu() {
  fill(0, 100, 150);
  textSize(64);
  textAlign(CENTER);
  text("SURVIVAL SHOOTER", width/2, 100);
  
  textSize(24);
  fill(200);
  text("Survive waves of zombies and reach stage 5 to win!", width/2, 180);
  
  textSize(18);
  fill(150);
  text("Controls:", width/2, 250);
  text("WASD - Move | Mouse - Aim | Click - Shoot", width/2, 280);
  text("SPACE - Reload (hold 5 seconds) | Collect power-ups from Strong Zombies", width/2, 310);
  
  // Play Button
  Button playBtn = new Button(width/2 - 100, 400, 200, 80, "PLAY", color(0, 200, 100));
  playBtn.display();
}

void handleMenuClick(float mx, float my) {
  Button playBtn = new Button(width/2 - 100, 400, 200, 80, "PLAY", color(0, 200, 100));
  if (playBtn.isClicked(mx, my)) {
    startNewGame();
  }
}

void startNewGame() {
  stage = 1;
  zombiesKilled = 0;
  zombiesPerStage = 5;
  health = 100;
  score = 0;
  gameState = 1;
  zombies.clear();
  bullets.clear();
  zombieBullets.clear();
  powerUps.clear();
  player.ammo = player.maxAmmo;
  player.reloadCounter = 0;
  player.invisibilityActive = false;
  player.invisibilityCounter = 0;
  spawnObstacles();
  spawnZombies();
}

void handleEndScreenClick(float mx, float my) {
  Button tryAgainBtn = new Button(width/2 - 150, 400, 140, 60, "TRY AGAIN", color(200, 100, 0));
  Button menuBtn = new Button(width/2 + 10, 400, 140, 60, "MAIN MENU", color(100, 100, 200));
  
  if (tryAgainBtn.isClicked(mx, my)) {
    startNewGame();
  } else if (menuBtn.isClicked(mx, my)) {
    gameState = 0; // Back to menu
  }
}

void displayHUD() {
  fill(255);
  textSize(20);
  text("Stage: " + stage + "/5", 20, 30);
  text("Zombies: " + zombies.size(), 20, 60);
  text("Health: " + (int)health, 20, 90);
  text("Score: " + score, 20, 120);
  text("Ammo: " + player.ammo + "/" + player.maxAmmo, 20, 150);
  
  // Draw health bar
  fill(200);
  rect(20, 160, 150, 20);
  fill(0, 255, 0);
  rect(20, 160, 150 * (health/100.0), 20);
  
  // Invisibility indicator
  if (player.invisibilityActive) {
    fill(150, 100, 255);
    textSize(18);
    float timeRemaining = (player.invisibilityDuration - player.invisibilityCounter) / 60.0;
    text("INVISIBLE! " + nf(timeRemaining, 0, 1) + "s", 20, 195);
  }
  // Reload indicator
  else if (spacePressed) {
    fill(255, 165, 0);
    textSize(18);
    text("RELOADING...", 20, 195);
    
    // Reload progress bar
    float reloadProgress = player.reloadCounter / 300.0; // 300 frames = 5 seconds
    fill(100, 150, 255);
    rect(20, 210, 200 * reloadProgress, 15);
    stroke(100, 150, 255);
    strokeWeight(2);
    noFill();
    rect(20, 210, 200, 15);
    noStroke();
  } else if (player.ammo == 0) {
    fill(255, 0, 0);
    textSize(16);
    text("OUT OF AMMO! Press R to reload", 20, 195);
  }
}

void displayGameOverScreen() {
  background(40, 40, 50);
  
  fill(255, 0, 0);
  textSize(64);
  textAlign(CENTER);
  text("GAME OVER", width/2, 100);
  
  fill(255);
  textSize(32);
  text("Final Score: " + score, width/2, 180);
  text("Stage Reached: " + stage + "/5", width/2, 230);
  text("Zombies Defeated: " + zombiesKilled, width/2, 280);
  
  // Buttons
  Button tryAgainBtn = new Button(width/2 - 150, 380, 140, 60, "TRY AGAIN", color(200, 100, 0));
  Button menuBtn = new Button(width/2 + 10, 380, 140, 60, "MAIN MENU", color(100, 100, 200));
  
  tryAgainBtn.display();
  menuBtn.display();
}

void displayWinScreen() {
  background(40, 40, 50);
  
  fill(0, 255, 0);
  textSize(64);
  textAlign(CENTER);
  text("VICTORY!", width/2, 100);
  
  fill(255);
  textSize(32);
  text("You survived all 5 stages!", width/2, 180);
  text("Final Score: " + score, width/2, 230);
  text("Total Zombies Defeated: " + zombiesKilled, width/2, 280);
  
  // Buttons
  Button tryAgainBtn = new Button(width/2 - 150, 380, 140, 60, "TRY AGAIN", color(200, 100, 0));
  Button menuBtn = new Button(width/2 + 10, 380, 140, 60, "MAIN MENU", color(100, 100, 200));
  
  tryAgainBtn.display();
  menuBtn.display();
}

void keyPressed() {
  if (key == 'w' || key == 'W') wPressed = true;
  if (key == 'a' || key == 'A') aPressed = true;
  if (key == 's' || key == 'S') sPressed = true;
  if (key == 'd' || key == 'D') dPressed = true;
  if (key == ' ') spacePressed = true;
}

void keyReleased() {
  if (key == 'w' || key == 'W') wPressed = false;
  if (key == 'a' || key == 'A') aPressed = false;
  if (key == 's' || key == 'S') sPressed = false;
  if (key == 'd' || key == 'D') dPressed = false;
  if (key == ' ') {
    spacePressed = false;
    player.reloadCounter = 0;
  }
}

void mousePressed() {
  if (gameState == 0) {
    // Menu screen - check button clicks
    handleMenuClick(mouseX, mouseY);
  } else if (gameState == 2 || gameState == 3) {
    // Game Over or Victory screen - check button clicks
    handleEndScreenClick(mouseX, mouseY);
  } else if (gameState == 1) {
    // Playing - shoot
    if (!spacePressed) {
      if (player.ammo > 0) {
        float angle = atan2(mouseY - player.y, mouseX - player.x);
        bullets.add(new Bullet(player.x, player.y, angle));
        player.ammo--;
      }
    }
  }
}

// Player class
class Player {
  float x, y;
  float size = 20;
  float speed = 3;
  int ammo = 30;
  int maxAmmo = 30;
  int reloadCounter = 0;
  int reloadTime = 300; // 300 frames = 5 seconds at 60fps
  boolean invisibilityActive = false;
  int invisibilityCounter = 0;
  int invisibilityDuration = 180; // 3 seconds at 60fps
  
  Player(float x, float y) {
    this.x = x;
    this.y = y;
  }
  
  void handleInput(boolean w, boolean a, boolean s, boolean d, ArrayList<Obstacle> obstacles) {
    float newX = x;
    float newY = y;
    
    if (w) newY -= speed;
    if (s) newY += speed;
    if (a) newX -= speed;
    if (d) newX += speed;
    
    // Constrain to screen
    newX = constrain(newX, size, width - size);
    newY = constrain(newY, size, height - size);
    
    // Check collision with obstacles
    boolean canMove = true;
    for (Obstacle obs : obstacles) {
      if (obs.collidesWith(newX, newY, size)) {
        canMove = false;
        break;
      }
    }
    
    if (canMove) {
      x = newX;
      y = newY;
    }
    
    // Handle manual reload
    if (spacePressed && ammo < maxAmmo) {
      reloadCounter++;
      if (reloadCounter >= reloadTime) {
        ammo = maxAmmo;
        reloadCounter = 0;
      }
    }
    
    // Handle invisibility counter
    if (invisibilityActive) {
      invisibilityCounter++;
      if (invisibilityCounter >= invisibilityDuration) {
        invisibilityActive = false;
        invisibilityCounter = 0;
      }
    }
  }
  
  void activateInvisibility() {
    invisibilityActive = true;
    invisibilityCounter = 0;
  }
  
  void update() {
    // No passive movement - only responds to input
  }
  
  void display() {
    // If invisible, make player semi-transparent
    if (invisibilityActive) {
      fill(0, 200, 255, 80); // 80 alpha = semi-transparent
    } else {
      fill(0, 200, 255);
    }
    circle(x, y, size);
    
    // Draw gun direction towards mouse
    float angle = atan2(mouseY - y, mouseX - x);
    float gunX = x + cos(angle) * 15;
    float gunY = y + sin(angle) * 15;
    
    if (invisibilityActive) {
      stroke(0, 200, 255, 80);
    } else {
      stroke(0, 200, 255);
    }
    strokeWeight(3);
    line(x, y, gunX, gunY);
    noStroke();
  }
}

// Bullet class
class Bullet {
  float x, y;
  float vx, vy;
  float speed = 8;
  float size = 5;
  
  Bullet(float x, float y, float angle) {
    this.x = x;
    this.y = y;
    this.vx = cos(angle) * speed;
    this.vy = sin(angle) * speed;
  }
  
  void update() {
    x += vx;
    y += vy;
  }
  
  void display() {
    fill(255, 255, 0);
    circle(x, y, size);
  }
  
  boolean isOffScreen() {
    return x < -10 || x > width + 10 || y < -10 || y > height + 10;
  }
}

// Zombie class
class Zombie {
  float x, y;
  float size = 15;
  float health = 100;
  float speed = 1.5;
  
  Zombie(float x, float y) {
    this.x = x;
    this.y = y;
  }
  
  void update(float playerX, float playerY) {
    // Don't move towards player if player is invisible
    if (player.invisibilityActive) {
      return;
    }
    
    // Move towards player
    float dx = playerX - x;
    float dy = playerY - y;
    float distance = sqrt(dx*dx + dy*dy);
    
    if (distance > 5) {
      x += (dx / distance) * speed;
      y += (dy / distance) * speed;
    }
  }
  
  void display() {
    // Body
    fill(100, 200, 100);
    circle(x, y, size);
    
    // Eyes
    fill(255, 0, 0);
    circle(x - 5, y - 3, 3);
    circle(x + 5, y - 3, 3);
    
    // Health bar
    fill(200);
    rect(x - 10, y - 25, 20, 3);
    fill(255, 0, 0);
    rect(x - 10, y - 25, 20 * (health/100.0), 3);
  }
  
  boolean collidesWith(float px, float py) {
    float distance = dist(x, y, px, py);
    return distance < size + 5;
  }
}

// Obstacle class
class Obstacle {
  float x, y, w, h;
  
  Obstacle(float x, float y, float w, float h) {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
  }
  
  void display() {
    fill(150, 100, 80);
    stroke(100, 70, 50);
    strokeWeight(2);
    rect(x, y, w, h);
    noStroke();
  }
  
  boolean collidesWith(float px, float py) {
    return px > x - 10 && px < x + w + 10 && py > y - 10 && py < y + h + 10;
  }
  
  boolean collidesWith(float px, float py, float radius) {
    // Check if circle collides with rectangle
    float closestX = constrain(px, x, x + w);
    float closestY = constrain(py, y, y + h);
    
    float distance = dist(px, py, closestX, closestY);
    return distance < radius;
  }
}

// Strong Zombie class - more HP and damage
class StrongZombie extends Zombie {
  StrongZombie(float x, float y) {
    super(x, y);
    this.health = 250; // More health
    this.size = 25; // Larger
    this.speed = 1.2; // Slightly slower
  }
  
  void display() {
    // Body - darker green for strong zombie
    fill(50, 150, 50);
    circle(x, y, size);
    
    // Eyes - yellow instead of red
    fill(255, 255, 0);
    circle(x - 7, y - 4, 4);
    circle(x + 7, y - 4, 4);
    
    // Health bar
    fill(200);
    rect(x - 15, y - 35, 30, 3);
    fill(255, 0, 0);
    rect(x - 15, y - 35, 30 * (health/250.0), 3);
    
    // Extra indicator showing it's a strong zombie
    fill(255, 200, 0);
    textSize(10);
    textAlign(CENTER);
    text("!", x, y + 5);
    textAlign(LEFT);
  }
}

// Power-up class
class PowerUp {
  float x, y;
  float size = 15;
  float rotation = 0;
  
  PowerUp(float x, float y) {
    this.x = x;
    this.y = y;
  }
  
  void display() {
    rotation += 0.05;
    
    // Draw glowing golden circle
    fill(255, 215, 0, 180);
    circle(x, y, size);
    
    // Draw outer glow
    noFill();
    stroke(255, 215, 0, 100);
    strokeWeight(2);
    circle(x, y, size + 5);
    noStroke();
    
    // Draw star inside
    fill(255, 255, 255);
    pushMatrix();
    translate(x, y);
    rotate(rotation);
    drawStar(0, 0, 5, 8, 4);
    popMatrix();
  }
  
  void drawStar(float x, float y, float radius1, float radius2, int npoints) {
    float angle = TWO_PI / npoints;
    beginShape();
    for (float a = -PI/2; a < TWO_PI - PI/2; a += angle) {
      float sx = x + cos(a) * radius2;
      float sy = y + sin(a) * radius2;
      vertex(sx, sy);
      sx = x + cos(a + angle/2) * radius1;
      sy = y + sin(a + angle/2) * radius1;
      vertex(sx, sy);
    }
    endShape(CLOSE);
  }
  
  boolean collidesWith(float px, float py) {
    float distance = dist(x, y, px, py);
    return distance < size + 10;
  }
}

// Shooting Zombie class - can shoot projectiles
class ShootingZombie extends Zombie {
  int shootCounter = 0;
  int shootCooldown = 120; // Shoot every 2 seconds
  
  ShootingZombie(float x, float y) {
    super(x, y);
    this.health = 150; // Medium health
    this.size = 18;
    this.speed = 1.8;
  }
  
  void update(float playerX, float playerY) {
    super.update(playerX, playerY);
    
    // Shoot at player periodically
    if (!player.invisibilityActive) {
      shootCounter++;
      if (shootCounter >= shootCooldown) {
        float dx = playerX - x;
        float dy = playerY - y;
        float distance = sqrt(dx*dx + dy*dy);
        
        if (distance < 400) { // Only shoot if player is close enough
          float angle = atan2(dy, dx);
          zombieBullets.add(new ZombieBullet(x, y, angle));
          shootCounter = 0;
        }
      }
    }
  }
  
  void display() {
    // Body - purple color for shooting zombie
    fill(150, 100, 200);
    circle(x, y, size);
    
    // Eyes - white
    fill(255, 255, 255);
    circle(x - 6, y - 3, 3);
    circle(x + 6, y - 3, 3);
    
    // Pupils - red
    fill(255, 0, 0);
    circle(x - 6, y - 3, 1.5);
    circle(x + 6, y - 3, 1.5);
    
    // Health bar
    fill(200);
    rect(x - 12, y - 28, 24, 3);
    fill(255, 0, 0);
    rect(x - 12, y - 28, 24 * (health/150.0), 3);
    
    // Gun indicator
    fill(255, 100, 100);
    textSize(9);
    textAlign(CENTER);
    text("G", x, y + 5);
    textAlign(LEFT);
  }
}

// Zombie Bullet class
class ZombieBullet {
  float x, y;
  float vx, vy;
  float speed = 4;
  float size = 4;
  
  ZombieBullet(float x, float y, float angle) {
    this.x = x;
    this.y = y;
    this.vx = cos(angle) * speed;
    this.vy = sin(angle) * speed;
  }
  
  void update() {
    x += vx;
    y += vy;
  }
  
  void display() {
    fill(255, 100, 100);
    circle(x, y, size);
  }
  
  boolean isOffScreen() {
    return x < -10 || x > width + 10 || y < -10 || y > height + 10;
  }
}
