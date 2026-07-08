// ---- 設定 ----
final int INITIAL_GIRAFFES = 10; // 最初にいるキリンの数
final int INITIAL_ZEBRAS   = 10; // 最初にいるシマウマの数

final float MIN_NECK = 15;       // 首の最短の長さ
final float MAX_NECK = 200;      // 首の最長の長さ
final float MUTATION_RANGE = 20;  // 1世代で首が変化する最大の量

final float INIT_MIN_NECK = 10;  // スタート時の首の最短
final float INIT_MAX_NECK = 20;  // スタート時の首の最長

final int GROUND_Y = 550;        // 地面の高さ（画面の下の方）
int count = 1;                   //世代

// ---- 生物のリスト（入れ物） ----
ArrayList<Giraffe> giraffes = new ArrayList<Giraffe>();//arrayList:可変数のオブジェクトを格納する配列リスト　giraffes:変数名
ArrayList<Zebra> zebras = new ArrayList<Zebra>();
PImage img;

// =====================================
// 最初に1回だけ実行される準備
// =====================================
void setup() {
  size(1000, 600); // 画面の大きさを横1000、縦600にする
  resetGame();     // ゲームの初期化（生き物を生み出す）
  img=loadImage("tree.png");
}

// 1秒間に60回、ずっと繰り返される描画
void draw() {
  background(#9CF5FC); // 空の色（水色）で画面を塗りつぶす

  // 地面を描く（緑色の四角）
  fill(#71C180);
  rect(0, GROUND_Y, width, height - GROUND_Y);//左上の座標、横幅、高さ
  
  //木
  imageMode(CORNER);//座標は左上を指定
  image(img,20,  GROUND_Y-80,  80, 100);
  image(img,500, GROUND_Y-89,  100,100);
  image(img,750, GROUND_Y-85,  90, 110);
  image(img,700, GROUND_Y-300, 100,340);
  image(img,200, GROUND_Y-300, 130,320);
  image(img,400, GROUND_Y-330, 80, 360);
  
  // シマウマを描く
  for (Zebra z : zebras) {
    z.x += random(-0.1, 0);//現在いる位置から-0.1～0の範囲で動く
    z.x = constrain(z.x, 0, width);//シマウマのｘ軸が0～widthの間にいるようにする
    z.draw();
  }
  
  // キリンを描く
  for (Giraffe g : giraffes) {
    g.x += random(0,0.1);
    g.x = constrain(g.x , 0 , width);
    g.draw();
  }
  
  // 画面上に説明テキストを表示
  fill(0);
  textSize(16);
  text("ENTER  to go next generation", 20, 40);
  text("Generation : "+count, 20,60); //現在の世代数を表示
}

// ゲーム開始
void resetGame() {
  giraffes.clear(); // キリンのリストを空にする
  zebras.clear();   // シマウマのリストを空にする

  // 最初のキリンを生み出す
  for (int i = 0; i < INITIAL_GIRAFFES; i++) {
    float neck = random(INIT_MIN_NECK, INIT_MAX_NECK); // 最初はみんな首が短め
    giraffes.add(new Giraffe(random(width), GROUND_Y, neck));
    //giraffes.add(new Giraffe());でarrayListのgiraffesを追加することができる。　（キリンの場所x軸、y軸、首の長さ）を指定
  }

  // 最初のシマウマを生み出す
  for (int i = 0; i < INITIAL_ZEBRAS; i++) {
    zebras.add(new Zebra(random(width), GROUND_Y));
  }
}

// =====================================
// 次の世代へ進む（Enterキーが押された時の処理）
// =====================================
void nextGeneration() {
  
  // 1. キリンの進化（首の長さをランダムに変え、位置もランダムにする）
  for (int i =giraffes.size()-1; i>=0 ; i-- ) {
    Giraffe g = giraffes.get(i);
    // 首の長さを変化させる（突然変異）
    g.neckLen += random(-MUTATION_RANGE+10, MUTATION_RANGE);
    // 首が長すぎたり短すぎたりしないように制限する
    g.neckLen = constrain(g.neckLen, MIN_NECK-20, MAX_NECK);
    
    if (g.neckLen < MIN_NECK){
      giraffes.remove(i);
      continue;
    }     
    // X座標をランダムに動かす
    g.x = random(width);
  }
  // 1頭ずつ子供を増やして補充する（最大10頭まで）
  if (giraffes.size() > 0 && giraffes.size() < INITIAL_GIRAFFES) {
    
    // 今生き残っているキリンの中から、ランダムに1頭「親」を選び出す
    int parentIndex = int(random(giraffes.size()));
    Giraffe parent = giraffes.get(parentIndex);//Giraffe型　parent変数名
    
    // 親の首の長さを引き継いだ「新しい子供」をリストに追加する！
    // 位置はランダム、地面の高さ、首の長さは親と同じ
    giraffes.add(new Giraffe(random(width), GROUND_Y, parent.neckLen));
  }
  
  // 2. シマウマの移動（位置をランダムにする）
  for (Zebra z : zebras) {
    // X座標をランダムに動かす
    z.x = random(width);
  }
}

// キーボードが押されたとき
void keyPressed() {
  if (key == ENTER) {
    count ++;
    nextGeneration(); // ENTERキーで次の世代へ（ランダム移動＆進化）
  }
}

// =====================================
// キリンの設計図（クラス）
// =====================================
class Giraffe {
  float x;         // 横の位置
  float groundY;   // 地面の高さ
  float neckLen;   // 首の長さ

  // 生まれたときの初期設定
  Giraffe(float x, float groundY, float neckLen) {
    this.x = x;
    this.groundY = groundY;
    this.neckLen = neckLen;
  }

  // キリンを描く
  void draw() {
    pushMatrix();
    translate(x, groundY); // キリンの足元を基準にする
    
    // 1. 足と体（黄色い四角）
    fill(#F7DF55);
    noStroke();
    rect(-15, -40, 30, 30); // 体
    stroke(#F7DF55);
    strokeWeight(4);
    line(-10, -10, -10, 0); // 後ろ足
    line(10, -10, 10, 0);   // 前足
    
    // 2. 首（長さに応じて上に伸びる線）
    strokeWeight(8);
    line(10, -35, 10, -35 - neckLen);
    
    // 3. 頭（小さな円）
    fill(#F7DF55);
    noStroke();
    ellipse(15, -35 - neckLen, 20, 15);
    
    popMatrix();
  }
}

// シマウマの設計図（クラス）
class Zebra {
  float x;         // 横の位置
  float groundY;   // 地面の高さ

  // 生まれたときの初期設定
  Zebra(float x, float groundY) {
    this.x = x;
    this.groundY = groundY;
  }

  // シマウマを描く
  void draw() {
    pushMatrix();
    translate(x, groundY); // シマウマの足元を基準にする
    
    // 体と足（グレーの四角と線で簡易表現）
    fill(#FCFAF5);
    noStroke();
    rect(-15, -25, 30, 20); // 体
    
    stroke(#FCFAF5);
    strokeWeight(3);
    line(-10, -5, -10, 0);  // 後ろ足
    line(10, -5, 10, 0);    // 前足
    
    // 頭
    noStroke();
    rect(5, -35, 12, 12);
    
    // しま模様の代わりに目印の黒線を一本
    stroke(0);
    strokeWeight(2);
    for (int i = 0; i < 30; i++) {
    // 6ピクセルごとに、最初の3ピクセルだけ黒にする
      if (i % 6 < 2) {
        stroke(0);   // 黒い線
      } else {
        stroke(255); // 白い線
      }
    line(-15 + i, -25, -15 + i, -5); // 縦の線を並べていく
    }
    
    popMatrix();
  }
}
