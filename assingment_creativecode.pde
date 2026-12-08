//   episodes.csv         (my data)
//   hxh_logo.png         (the logo picture)
//   hisoka_logo.png      (my picture for the Hisoka episodes)
//   no_hisoka_logo.png   (my picture for the episodes without Hisoka)
//   hisoka_theme.mp3     (the audio file of Hisoka's theme)

import processing.sound.*;   // plays sound

SoundFile hisokaTheme;       // variable that holds the audio file

PImage logo;
PImage hisokaLogo;     
PImage noHisokaLogo;   
Table table;

// list that holds one episode object for every episode
ArrayList<Episode> episodes = new ArrayList<Episode>();

String[] types = {"Adventure", "Strategy", "Character development", "Action", "Comedy"};
int[] totalInType = new int[5];   // how many episodes are in each type

// the graph layout/where it is on the sketch
int left = 100;
int right = 1450;
int top = 60;
int bottom = 700;

// true = screen is cleared, false = graph is showing
boolean cleared = false;

// where the button is on the sketch
int btnX = 1250;
int btnY = 10;
int btnW = 200;
int btnH = 35;

void setup() {
  size(1500, 850);

  logo = loadImage("hxh_logo.png");
  hisokaLogo = loadImage("hisoka_logo.png");
  noHisokaLogo = loadImage("no_hisoka_logo.png");         // loads the two pictures for wether hisoka appears or no
  hisokaTheme = new SoundFile(this, "hisoka_theme.mp3");   // loads my audio from the data folder
  table = loadTable("episodes.csv", "header");

  // loop 1: count how many episodes are in each type
  for (TableRow row : table.rows()) {
    String name = row.getString(0).trim();
    if (name.length() > 0) {            // skip the empty row
      String type = cleanType(row.getString(4));
      int t = findType(type);
      totalInType[t]++;
    }
  }

  // loop 2: make an Episode object for every row
  float columnWidth = (right - left) / types.length;
  int[] doneInType = new int[5];   // how many  made so far in each type

  for (TableRow row : table.rows()) {
    String name = row.getString(0).trim();
    if (name.length() == 0) {
      continue;                       // skip the empty row
    }

    float rating = row.getFloat(2);
    String hisoka = row.getString(3).trim();
    String watchDate = row.getString(1).trim();   // NEW: the watch date column
    String type = cleanType(row.getString(4));
    int t = findType(type);

    // x: middle of this type's column, then spread the episodes out around that middle
    float columnMiddle = left + columnWidth * t + columnWidth / 2;
    float gap = 25;
    float x = columnMiddle + (doneInType[t] - (totalInType[t] - 1) / 2.0) * gap;

    // y: turn the rating into a position on the screen
    float y = map(rating, 0, 10, bottom, top);

    // make a new Episode and add it to the list
    episodes.add(new Episode(name, rating, type, hisoka, watchDate, x, y));

    doneInType[t]++;
  }
}

void draw() {
  background(255);

  // if cleared is true, draw the list and the button, then stop
  if (cleared) {
    drawList();     // NEW
    drawButton();
    return;
  }

  drawAxes();

  // go through the list and tell every episode to draw itself
  for (Episode e : episodes) {
    e.display();
  }

  drawButton();
}

// NEW: writes the numbers 1 to 25 with the episode name next to each one
void drawList() {
  fill(0);
  textAlign(LEFT, TOP);
  textSize(24);
  text("Episode list", 60, 40);

  // NEW: this starts as false each frame, and becomes true if the mouse is over a Hisoka episode number
  boolean overHisoka = false;

  // go through every episode in the list
  for (int i = 0; i < episodes.size(); i++) {
    int col = i % 5;                  // which column (0 to 4) - % gives the remainder
    int row = i / 5;                  // which row (0 to 4)

    float x = 60 + col * 285;         // each column is 285 pixels apart
    float y = 130 + row * 130;        // each row is 130 pixels apart

    // the number (i starts at 0 so we add 1)
    fill(0);
    textSize(28);
    text(i + 1, x, y);

    // the episode name next to the number (the box stops long names running off the screen)
    Episode e = episodes.get(i);
    textSize(14);
    text(e.name, x + 50, y + 5, 220, 100);

    // put a picture under the number: one if Hisoka appears, a different one if he doesn't
    imageMode(CORNER);                           // draw from the top left corner of the picture
    if (e.hisoka.equalsIgnoreCase("Yes")) {
      image(hisokaLogo, x, y + 40, 120, 85);      // x, y, width, height
    } else {
      image(noHisokaLogo, x, y + 40, 120, 85);    // the "No" picture
    }

    // if the mouse is over this number, show the date the episode was watched
    // (the number is roughly 45 pixels wide and 35 pixels tall)
    if (mouseX > x && mouseX < x + 45 && mouseY > y && mouseY < y + 35) {
      fill(0);
      textSize(14);
      textAlign(LEFT, TOP);
      text("Watched: " + e.watchDate, x, y + 22);

      // NEW: if Hisoka is in this episode, remember that the mouse is over a Hisoka episode
      if (e.hisoka.equalsIgnoreCase("Yes")) {
        overHisoka = true;
      }
    }
  }

  // NEW: after checking every episode, play or stop the theme
  // isPlaying() stops the song restarting over and over every frame
  if (overHisoka && !hisokaTheme.isPlaying()) {
    hisokaTheme.play();
  }
  if (!overHisoka && hisokaTheme.isPlaying()) {
    hisokaTheme.stop();
  }
}

// ---------- the Episode class ----------
// A class is like a blueprint. Every episode we make from it
// stores its own information and knows how to draw itself.
class Episode {
  String name;
  float rating;
  String type;
  String hisoka;     // "Yes" or "No"
  String watchDate;  // NEW: the day the episode was watched
  float x;
  float y;

  // the constructor: runs when we write "new Episode(...)"
  Episode(String name, float rating, String type, String hisoka, String watchDate, float x, float y) {
    this.name = name;
    this.rating = rating;
    this.type = type;
    this.hisoka = hisoka;
    this.watchDate = watchDate;
    this.x = x;
    this.y = y;
  }

  // draws this episode's logo
  void display() {
    imageMode(CENTER);
    image(logo, x, y, 20, 20);
  }
}

// draws the button
void drawButton() {
  stroke(0);
  fill(220);
  rect(btnX, btnY, btnW, btnH, 6);

  fill(0);
  textAlign(CENTER, CENTER);
  textSize(14);
  text("Clear / Show graph", btnX + btnW / 2, btnY + btnH / 2);
}

// runs every time the mouse is clicked
void mousePressed() {
  // check if the click was inside the button
  if (mouseX > btnX && mouseX < btnX + btnW && mouseY > btnY && mouseY < btnY + btnH) {
    cleared = !cleared;   // flips true to false, or false to true

    // NEW: if we go back to the graph while the theme is playing, stop it
    // (drawList() isn't running on the graph screen, so it can't stop it itself)
    if (!cleared && hisokaTheme.isPlaying()) {
      hisokaTheme.stop();
    }
  }
}

// works out which column a type belongs in (0 to 4)
int findType(String type) {
  for (int i = 0; i < types.length; i++) {
    if (types[i].equals(type)) {
      return i;
    }
  }
  return 0;
}

// removes extra spaces and fixes the "Comdey" typo
String cleanType(String type) {
  type = type.trim();
  if (type.equals("Comdey")) {
    type = "Comedy";
  }
  return type;
}

// the axes
void drawAxes() {
  stroke(0);
  fill(0);
  line(left, top, left, bottom);
  line(left, bottom, right, bottom);

  textAlign(RIGHT, CENTER);
  textSize(14);
  for (int rating = 0; rating <= 10; rating++) {
    float y = map(rating, 0, 10, bottom, top);
    line(left - 5, y, left, y);
    text(rating, left - 10, y);
  }

  textAlign(CENTER, CENTER);
  float columnWidth = (right - left) / types.length;
  for (int i = 0; i < types.length; i++) {
    float x = left + columnWidth * i + columnWidth / 2;
    text(types[i], x, bottom + 25);

    if (i > 0) {
      stroke(220);
      line(left + columnWidth * i, top, left + columnWidth * i, bottom);
      stroke(0);
    }
  }

  textSize(18);
  text("Episode type", (left + right) / 2, bottom + 65);
  text("Episode rating", left, top - 25);
}
