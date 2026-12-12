// remkm の ESP32-S3 ボード（N16R8・Type-C 2 口）用ケース
// 下ケース（tray）と蓋（lid）の 2 部品。重ね合わせ（ラップ）ではめ、返しの出っ張りが溝のくぼみに落ちて止まる。
//
// 座標: 基板の Type-C 側の端を x=0、x はアンテナへ向かって増える。
//       y は基板の奥の辺（GND・TX・RX… の列）から手前（3V3・3V3・RST… の列）へ増える。
//       z=0 は基板の下面。
//       実測は「手前の辺からの距離」なので、y = pcb_w - 実測値 にしている（鏡像にしないため）。
//
// 書き出し:
//   openscad -D 'part="tray"' -o tray.stl remkm-case.scad
//   openscad -D 'part="lid"'  -o lid.stl  remkm-case.scad
//   openscad -D 'part="both"' -o both.stl remkm-case.scad   # 2 つを 1 回で刷る
// ./build.sh で 3 つの STL と both.stl の G-code（OrcaSlicer の CLI、設定は slicer/）をまとめて作る。
// フォント: ロゴの Rubik Mono One は fonts/ に同梱（OFL。fonts/RubikMonoOne-OFL.txt）。COM / USB は Noto Sans CJK JP Black。
// 印刷: tray は底を下、lid は天面を下（書き出した向きのまま）。サポートなし。PLA・0.4 mm ノズル想定。

part = "both";        // "tray" / "lid" / "both"（2 つを並べて 1 回で刷る）/ "assembly"（組んだ状態の確認）

// ---- 実測値（mm）----
pcb_l = 57;           // 基板の長さ（アンテナを除く）
pcb_w = 28.5;         // 基板の幅
pcb_t = 1.6;          // 基板の厚み（標準値。測っていない）
ant_l = 6;            // アンテナが基板からはみ出す長さ
ant_w = 18;           // アンテナの幅（中央にあるとみなす）
mod_h = 3.5;          // モジュールの基板上面からの高さ（確認用の外形だけに使う。上からの押さえは 2026-12-09 になくした）
mod_l = 25.5;         // モジュールの長さ（ESP32-S3-WROOM の公称値。アンテナ込み）

usb_edge = 3.4;       // 基板の長い辺から Type-C の口の端まで（2 口対称とみなす）
usb_w = 8.94;         // Type-C の口の幅（標準値）
usb_h = 3.26;         // Type-C の口の高さ（標準値）
usb_top = 5;          // Type-C の上面（基板の下面から）

below = 13 - usb_top; // 基板の下面からピンの先まで（全高 13 - 5）

led = [21, 12];       // フルカラー LED の中心（Type-C 側の端から, 手前の辺から）
led_s = 5;            // LED の大きさ
rst = [34.2, 19.3];   // RST ボタン（3 回目の印刷を見て 1 mm 奥＝アンテナ側へ。2026-12-09。
                      // 4 回目で短辺方向へずらしてしまい、2 つの穴が 0.5 mm ずれて並んだ。6 回目を見てさらに 0.2 mm。2026-12-11）
boot = [28.7, 19.3];  // BOOT ボタン（同じく 0.5 mm アンテナ側へ）
btn_top = pcb_t + 1.5; // ボタンの上面（基板の下面から）。測っていない。トンネルが当たるなら下げる

// ---- 設計値 ----
clr = 0.3;            // 基板と内壁のすき間
len_add = 1;          // 長い方向（アンテナ側）だけ足す余裕。0 では短くて入らなかった（2026-12-08）
wall = 3.8;           // 側面の壁（蓋の溝の外に約 2 mm、くぼみのところで約 1.7 mm 残す）。2.0 ではバリ取りで蓋の側面が割れた（2026-12-11）。
                      // 返しを 1.6 mm にした分だけ足した（2026-12-12）
usb_wall = 1.2;       // Type-C 側の壁（薄いほどプラグが奥まで入る）
floor_t = 1.6;        // 底の厚み
top_t = 2.4;          // 天面の厚み（1.6 では蓋が反った。ロゴを 1.0 mm 刻むと下が 0.6 mm しか残らない。2026-12-09）
head = 0.5;           // Type-C 上面と天井のすき間
usb_press = head - 0.2; // Type-C を上から押さえる当たりの高さ（天井から）。head ちょうどでは蓋が浮いた（6 回目の印刷。2026-12-11）
pin_clr = 0.5;        // ピンの先と底のすき間
usb_clr = 0.4;        // Type-C の口の穴の余裕（片側）
lip_t = 1.6;          // はめ合いの返し（下ケース側）の厚み。0.8 では折れた（2026-12-12）
lip_h = 3.5;          // 返しの高さ。2 では締まりが悪かった（2026-12-08）。溝の奥は in_z1 より下に収める
lap_c = 0.15;         // はめ合いのすき間（片側）。きつければ増やす
snap = 0.3;           // 返しの外側（長い辺）の出っ張り。蓋の溝のくぼみに落ちてカチッと止まる。硬すぎれば減らす
snap_h = 1.2;         // 出っ張りの高さ（三角の断面）
snap_len = 30;        // 出っ張りの長さ（長い辺の中央）
snap_top = 0.4;       // 返しの上端から出っ張りの上端まで（閉まる直前で乗り越える）
plug_w = 12.4;        // Type-C プラグの根元（モールド）の幅の想定。USB 側の角の出っ張りはこの外だけに付ける
corner_skin = 1.2;    // USB 側の角で、蓋の溝の外（USB 側の面）に残す厚み
corner_skin_y = 1.0;  // USB 側の角で、回り込んだ溝の端の先（口の側）に残す厚み
btn_d = 3;            // ボタンを押す穴（つまようじ用）
btn_wall = 1.2;       // ボタンの穴のトンネルの壁
btn_gap = 0.5;        // トンネルの下端とボタンのすき間
label = true;         // Type-C 側の側面（各口の下）に COM / USB を刻む
label_depth = 1.0;     // 天面の刻み（ロゴ）の深さ。天面を下にして刷るので 1 層目が潰れる。0.6 では埋まった（pole_cap）
side_depth = 0.5;     // 側面の刻みの深さ（Type-C 側の壁は usb_wall = 1.2 しかない）
side_size = 4;        // 側面の文字の大きさ（2 口の中心の間隔が約 12.7 mm なので、これ以上は隣とくっつく）
top_label = false;    // 天面の Type-C 側の端（各口の上）にも C / U を刻む。太らせても 1 層目でつぶれて読めないのでやめた（2026-12-11）
top_size = side_size; // 天面の C / U の大きさ。3 mm の COM / USB は潰れて読めなかった（4 回目の印刷）
top_depth = 1.4;      // 天面の C / U の深さ（天面 2.4 mm に 1.0 mm 残す）
top_bold = 0.3;       // 天面の C / U を太らせる量（片側）。線が約 0.9 mm では 1 層目のつぶれで口がふさがった（5 回目の印刷）
top_label_x = 3.5;    // 天面の C / U の中心の x（ロゴの左端は約 10.4）
label_font = "Noto Sans CJK JP:style=Black";  // 側面の COM / USB。線が太いほど溝が残る
logo = "remkm";       // 天面に刻む。"" で刻まない（Rubik Mono One は大文字だけなので REMKM になる）
logo_size = 8;        // 幅は約 47 mm
logo_font = "Rubik Mono One";   // fonts/ に同梱（OFL）
logo_y = 21;          // ロゴの中心の y（モデル座標）。x は天面の中央。ボタンの穴（y 約 9）を避ける

$fn = 48;

use <fonts/RubikMonoOne-Regular.ttf>

// ---- 導出値 ----
L = pcb_l + ant_l;
in_x0 = -clr;            in_x1 = L + clr + len_add;
in_y0 = -clr;            in_y1 = pcb_w + clr;
in_z0 = -(below + pin_clr);
in_z1 = usb_top + head;
out_x0 = in_x0 - usb_wall;  out_x1 = in_x1 + wall;
out_y0 = in_y0 - wall;      out_y1 = in_y1 + wall;
out_z0 = in_z0 - floor_t;   out_z1 = in_z1 + top_t;
z_split = usb_top - usb_h - usb_clr;   // 口の穴の下端で分ける

function fy(y) = pcb_w - y;            // 手前の辺からの実測値 → モデルの y
usb_ports = [usb_edge, pcb_w - usb_edge - usb_w];  // 2 口の y の始まり（モデル座標）
// usb_ports[0] が奥側 = COM、[1] が手前側 = ネイティブ USB（1 回目の印刷では逆に刻んでいた。2026-12-08）

module rrect(x0, y0, x1, y1, r) {
    translate([x0, y0]) offset(r = r) offset(delta = -r) square([x1 - x0, y1 - y0]);
}
// USB 側の角の出っ張り。返しを角で曲げて USB 側へ回り込ませるために、プラグの根元に当たらない角だけ壁を外へ厚くする
corner_y0 = usb_ports[0] + usb_w / 2 - plug_w / 2 - 0.3;   // 奥の角の出っ張りの終わり（y）
corner_y1 = usb_ports[1] + usb_w / 2 + plug_w / 2 + 0.3;   // 手前の角の出っ張りの始まり（y）
corner_x0 = in_x0 - lip_t - lap_c - corner_skin;           // 出っ張りの外の面（x）
lip_y0 = corner_y0 - lap_c - corner_skin_y;                // USB 側へ回り込んだ返しの端（y）
lip_y1 = corner_y1 + lap_c + corner_skin_y;
module outer2d() {
    rrect(out_x0, out_y0, out_x1, out_y1, 2);
    rrect(corner_x0, out_y0, out_x0 + 3, corner_y0, 1);
    rrect(corner_x0, corner_y1, out_x0 + 3, out_y1, 1);
}
// 返しの 2D（g は外へ広げる量。溝は lap_c だけ大きく、USB 側の切れ目は lap_c だけ狭い）
module lip2d(g) {
    difference() {
        offset(delta = lip_t + g) cavity2d();
        translate([out_x0 - 10, lip_y0 + g]) square([in_x0 - out_x0 + 10 + 0.01, lip_y1 - lip_y0 - 2 * g]);
    }
}
module cavity2d() { translate([in_x0, in_y0]) square([in_x1 - in_x0, in_y1 - in_y0]); }

// 返しの長い辺の外側に付ける三角の出っ張り（face は面の y、dir は外向き ±1、p は出っ張り、h は高さ）
module snap_ridges(face0, face1, p, h, len) {
    z1 = z_split + lip_h - snap_top + (h - snap_h) / 2;   // 大きさが違っても中心の高さをそろえる
    for (f = [[face0, -1], [face1, 1]])
        translate([(in_x0 + in_x1 - len) / 2, f[0], z1 - h])
            rotate([90, 0, 90]) linear_extrude(len)
                polygon([[0, 0], [f[1] * p, h / 2], [0, h]]);
}

// Type-C の穴（角を丸めた長方形）。壁を貫通させる
module usb_holes() {
    for (y = usb_ports)
        translate([out_x0 - 1, y - usb_clr, usb_top - usb_h - usb_clr])
            rotate([90, 0, 90]) linear_extrude(usb_wall + clr + 2)
                rrect(0, 0, usb_w + 2 * usb_clr, usb_h + 2 * usb_clr, 1.2);
}

// ロゴの 2D。R の中の島（穴）は埋める。小さい島は天面を下にして刷る 1 層目でベッドにつかず、溝をふさいだ（5 回目の印刷）。
// R の上半分（y > 0）は柱と丸い腹でほぼ凸なので、その凸包を重ねると島だけが埋まる。logo_fill は R の範囲（文字の中心が原点）
logo_fill = [-23, -13.3, 0, 5];   // x0, x1, y0, y1
module logo_text() { text(logo, size = logo_size, halign = "center", valign = "center", font = logo_font); }
module logo2d() {
    logo_text();
    hull() intersection() {
        logo_text();
        translate([logo_fill[0], logo_fill[2]]) square([logo_fill[1] - logo_fill[0], logo_fill[3] - logo_fill[2]]);
    }
}

// 下ケース
module tray() {
    difference() {
        union() {
            translate([0, 0, out_z0]) linear_extrude(z_split - out_z0) outer2d();
            // 返し（Type-C 側の壁以外の 3 辺。Type-C 側は角を曲がって両端の角の出っ張りの中まで回り込む）
            translate([0, 0, z_split]) linear_extrude(lip_h) difference() {
                lip2d(0);
                cavity2d();
            }
            snap_ridges(in_y0 - lip_t, in_y1 + lip_t, snap, snap_h, snap_len);
        }
        translate([0, 0, in_z0]) linear_extrude(in_z1 - in_z0 + 1) cavity2d();
        usb_holes();
        // 刻印（Type-C 側から見て読める向き。各口の真下の、口の下端と底の間）
        if (label)
            for (p = [[usb_ports[0] + usb_w / 2, "COM"], [usb_ports[1] + usb_w / 2, "USB"]])
                translate([out_x0 + side_depth, p[0], (out_z0 + z_split) / 2])
                    rotate([90, 0, -90]) linear_extrude(side_depth + 1)
                        text(p[1], size = side_size, halign = "center", valign = "center", font = label_font);
    }
    // 基板を下から支える柱（裏面のこの位置に部品がないこと）
    for (x = [10, 45])
        translate([x, pcb_w / 2, in_z0]) cylinder(d = 4, h = -in_z0);
}

// 蓋
module lid() {
    difference() {
        translate([0, 0, z_split]) linear_extrude(out_z1 - z_split) outer2d();
        translate([0, 0, z_split - 1]) linear_extrude(in_z1 - z_split + 1) cavity2d();
        // 返しが入る溝
        translate([0, 0, z_split - 1]) linear_extrude(lip_h + lap_c + 1) lip2d(lap_c);
        // 出っ張りが落ちるくぼみ（少し大きめ）
        snap_ridges(in_y0 - lip_t - lap_c, in_y1 + lip_t + lap_c, snap + 0.05, snap_h + 0.4, snap_len + 1);
        usb_holes();
        // LED の窓はなし（明るすぎてシールでふさぐのが定番のため）
        // ボタンの穴（下のトンネルまで貫通）
        for (b = [rst, boot]) translate([b[0], fy(b[1]), btn_top]) cylinder(d = btn_d, h = out_z1 - btn_top + 1);
        // 天面の C（COM）/ U（USB）（ロゴと同じ向き。各口の真上）
        if (top_label)
            for (p = [[usb_ports[0] + usb_w / 2, "C"], [usb_ports[1] + usb_w / 2, "U"]])
                translate([top_label_x, p[0], out_z1 - top_depth])
                    linear_extrude(top_depth + 1)
                        offset(delta = top_bold)
                            text(p[1], size = top_size, halign = "center", valign = "center", font = label_font);
        // 刻印（USB 側を左にして読める向き）
        if (logo != "")
            translate([(out_x0 + out_x1) / 2, logo_y, out_z1 - label_depth])
                linear_extrude(label_depth + 1)
                    logo2d();
    }
    // ボタンの穴のトンネル（天井からボタンの手前まで。つまようじを導く）
    difference() {
        for (b = [rst, boot]) translate([b[0], fy(b[1]), btn_top + btn_gap])
            cylinder(d = btn_d + 2 * btn_wall, h = in_z1 - btn_top - btn_gap + 0.01);
        for (b = [rst, boot]) translate([b[0], fy(b[1]), btn_top]) cylinder(d = btn_d, h = in_z1);
    }
    // 基板を上から押さえる当たり（Type-C の上だけ。モジュールの上の当たりは蓋が閉まりにくくなるのでなくした。2026-12-09）
    for (y = usb_ports)
        translate([0.5, y + 1, in_z1 - usb_press]) cube([4, usb_w - 2, usb_press + 0.01]);
}

// 確認用の基板の外形
module board() {
    color("green") cube([pcb_l, pcb_w, pcb_t]);
    color("silver") translate([L - mod_l, (pcb_w - ant_w) / 2, pcb_t]) cube([mod_l, ant_w, mod_h]);
    color("yellow") for (y = [0, pcb_w - 2.54]) translate([0, y, -2.8]) cube([pcb_l, 2.54, 2.8]);
    color("gray") for (y = usb_ports) translate([0, y, usb_top - usb_h]) cube([7.3, usb_w, usb_h]);
    color("white") translate([led[0] - led_s / 2, fy(led[1]) - led_s / 2, pcb_t]) cube([led_s, led_s, 1.6]);
}

if (part == "tray") tray();
else if (part == "lid") translate([0, 0, out_z1]) rotate([180, 0, 0]) lid();
else if (part == "assembly") { tray(); board(); %lid(); }
else {
    // 2 つを印刷の向きで並べて、どちらも z=0 に置く（1 回で刷る用）。
    // 長辺を前後（Y）に向け、Type-C 側を手前、左に tray・右に lid（ベッドの場所で積層の具合が違うので、
    // GUI でうまく刷れた並べ方に合わせた。2026-12-09）。スライサーが全体をベッドの中央に置く
    rotate([0, 0, 90]) {
        translate([0, 0, -out_z0]) tray();
        translate([0, 2 * out_y0 - 12, out_z1]) rotate([180, 0, 0]) lid();   // 間は 12 mm（5 mm のブリム同士がくっつかないように）
    }
}
