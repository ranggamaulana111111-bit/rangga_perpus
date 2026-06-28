import 'dart:ui';
import '../models/book.dart';

final List<Book> books = [

  Book(
    id: 1,
    title: 'Laskar Pelangi',
    author: 'Andrea Hirata',
    description:
        'Kisah inspiratif tentang perjuangan anak-anak desa Belitung dalam mengejar pendidikan di sekolah yang sederhana. Novel ini menggambarkan semangat, persahabatan, dan mimpi besar di tengah keterbatasan.',
    category: 'Fiksi',
    year: 2005,
    pageCount: 534,
    rating: 4.5,
    coverColor1: const Color(0xFFFF6F00),
    coverColor2: const Color(0xFFBF360C),
    coverImageUrl: 'assets/images/covers/book_1.jpg',
    content: '''
Bab 1: Sekolah Miskin

Namaku Ikal. Aku lahir di Belitung, sebuah pulau kecil yang tenang di pesisir timur Sumatera. Pulau ini terkenal dengan lada putihnya, dan juga dengan tambang timahnya yang tak pernah habis. Namun, di balik kekayaan alam itu, hidup kami—anak-anak Belitung—adalah kehidupan yang sederhana, bahkan miskin.

Sekolah tempat kami belajar bernama SD Muhammadiyah. Sekolah ini nyaris roboh. Catnya mengelupas di mana-mana. Atapnya bocor. Papan tulisnya hitam namun sudah berlubang di beberapa tempat. Namun, sekolah ini adalah satu-satunya harapan bagi kami.

Hari pertama masuk sekolah adalah hari yang tak akan pernah kulupakan. Bu Muslimah, guru kami yang cantik dan sabar, berdiri di depan kelas dengan senyum yang menenteramkan. Beliau mengajarkan kami membaca, menulis, dan berhitung dengan metode yang unik.

Namun, keadaan sekolah kami sangat memprihatinkan. Kami kekurangan kapur tulis. Buku pelajaran hanya beberapa buah dan harus bergantian. Seragam sekolah kami adalah baju bekas yang diwariskan dari kakak ke adik.

Tapi kami tidak pernah mengeluh. Karena kami punya mimpi. Mimpi untuk menjadi seseorang yang berguna. Mimpi untuk mengubah nasib keluarga. Dan Bu Muslimah selalu mengatakan, "Jangan pernah menyerah pada mimpi kalian, anak-anak. Karena mimpi adalah awal dari segalanya."
''',
  ),
  Book(
    id: 2,
    title: 'Bumi Manusia',
    author: 'Pramoedya Ananta Toer',
    description:
        'Novel epik yang mengisahkan perjuangan Minke, seorang pribumi terdidik di era kolonial Belanda, dalam mencari jati diri dan keadilan di tengah penindasan.',
    category: 'Fiksi Sejarah',
    year: 1980,
    pageCount: 535,
    rating: 4.7,
    coverColor1: const Color(0xFF1A237E),
    coverColor2: const Color(0xFF4A148C),
    coverImageUrl: 'assets/images/covers/book_2.jpg',
    content: '''
Bab 1: Pertemuan

Aku, Minke, adalah seorang pribumi yang beruntung. Bersekolah di HBS, sekolah Belanda yang hanya bisa dimasuki oleh segelintir anak pribumi. Ayahku seorang bupati yang berpikiran maju. Beliau menginginkan anaknya mendapat pendidikan seperti anak-anak Belanda.

Suatu hari, di saat jam istirahat, aku melihat seorang gadis di halaman sekolah. Rambutnya panjang sebahu. Matanya coklat jernih. Kulitnya putih kemerahan. Dia bukan anak Belanda sepenuhnya. Dia adalah keturunan campuran. Namanya Annelies Mellema.

Pertemuan itu mengubah hidupku. Annelies adalah putri dari Nyai Ontosoroh, seorang pribumi yang menjadi nyai—selir—seorang Belanda bernama Mellema. Meskipun status mereka rendah di mata masyarakat, Nyai Ontosoroh adalah wanita yang cerdas dan mandiri. Beliau mengelola sendiri peternakan keluarganya.

Namun, hidup di masa kolonial tidaklah mudah. Kami selalu dipandang rendah. Pribumi dianggap tak lebih dari kuli. Dan aku, meskipun bersekolah di HBS, tetaplah pribumi di mata mereka. Sebuah perjuangan panjang dimulai.
''',
  ),
  Book(
    id: 3,
    title: 'Filosofi Teras',
    author: 'Henry Manampiring',
    description:
        'Pengenalan praktis tentang filosofi Stoa yang relevan dengan kehidupan modern. Buku ini mengajarkan cara mengendalikan emosi dan fokus pada hal-hal yang bisa kita kendalikan.',
    category: 'Non-Fiksi',
    year: 2018,
    pageCount: 304,
    rating: 4.3,
    coverColor1: const Color(0xFF00695C),
    coverColor2: const Color(0xFF004D40),
    coverImageUrl: 'assets/images/covers/book_3.jpg',
    content: '''
Pendahuluan: Mengapa Stoa?

Anda mungkin pernah mendengar istilah "stoik" atau "stoisme" dalam percakapan sehari-hari. Seseorang yang tabah menghadapi musibah sering disebut "stoik". Atau seseorang yang tidak mudah terbawa emosi.

Stoisme adalah filosofi yang lahir di Yunani kuno sekitar tahun 300 SM, yang didirikan oleh Zeno dari Citium. Namun, filosofi ini justru mencapai puncak popularitasnya di Roma kuno, melalui tokoh-tokoh seperti Seneca, Epictetus, dan Kaisar Marcus Aurelius.

Apa yang membuat Stoisme relevan hingga kini? Stoisme mengajarkan kita untuk membedakan antara apa yang bisa kita kendalikan dan apa yang tidak bisa kita kendalikan. Kebahagiaan, menurut Stoa, terletak pada kemampuan kita untuk fokus pada hal-hal yang ada dalam kendali kita: pikiran, sikap, dan tindakan kita.

Stoisme bukanlah tentang menekan emosi atau menjadi pasif. Justru sebaliknya, Stoisme mengajarkan kita untuk hidup aktif, bermoral, dan berkontribusi pada masyarakat. Kita diajarkan untuk menyayangi sesama, menerima takdir dengan lapang dada, dan terus berusaha menjadi versi terbaik dari diri kita.

Di dalam buku ini, kita akan menjelajahi prinsip-prinsip Stoisme dan bagaimana menerapkannya dalam kehidupan modern.
''',
  ),
  Book(
    id: 4,
    title: 'Atomic Habits',
    author: 'James Clear',
    description:
        'Buku panduan praktis untuk membangun kebiasaan baik dan menghentikan kebiasaan buruk melalui perubahan kecil yang konsisten. Berbasis riset ilmiah dan mudah diterapkan.',
    category: 'Non-Fiksi',
    year: 2018,
    pageCount: 320,
    rating: 4.6,
    coverColor1: const Color(0xFF1565C0),
    coverColor2: const Color(0xFF0D47A1),
    coverImageUrl: 'assets/images/covers/book_4.jpg',
    content: '''
Bab 1: Kekuatan Perubahan Kecil

Pada suatu hari di tahun 2003, seorang mahasiswa bernama James Clear mengalami kecelakaan mengerikan. Wajahnya hancur terkena tongkat baseball saat bermain. Ia harus menjalani operasi rekonstruksi yang panjang dan menyakitkan.

Namun, dari pengalaman pahit itu, lahirlah sebuah penemuan penting. James menyadari bahwa perubahan besar tidak terjadi dalam semalam. Yang mengubah hidupnya adalah kebiasaan-kebiasaan kecil yang ia lakukan setiap hari.

Konsepnya sederhana: jika Anda ingin menjadi 1% lebih baik setiap hari, maka pada akhir tahun Anda akan menjadi 37 kali lebih baik. Sebaliknya, jika Anda menjadi 1% lebih buruk setiap hari, Anda akan merosot ke hampir nol.

Inilah yang disebut Atomic Habits—kebiasaan atomik. Kebiasaan kecil yang menjadi bahan bangunan dari hasil yang luar biasa. Seperti atom yang membentuk molekul, kebiasaan kecil membentuk hidup Anda.

Masalahnya, kita sering meremehkan kekuatan perubahan kecil. Kita ingin hasil instan. Kita ingin otot terbentuk dalam seminggu, buku selesai dalam sehari, dan bisnis sukses dalam sebulan. Padahal, semua hasil besar membutuhkan waktu.

Buku ini akan memandu Anda melalui sistem empat langkah untuk membangun kebiasaan baik: isyarat, keinginan, respons, dan imbalan.
''',
  ),
  Book(
    id: 5,
    title: 'Sapies',
    author: 'Yuval Noah Harari',
    description:
        'Perjalanan singkat sejarah umat manusia dari zaman batu hingga revolusi teknologi. Buku ini mengupas bagaimana Homo sapiens menjadi penguasa dunia.',
    category: 'Non-Fiksi',
    year: 2011,
    pageCount: 512,
    rating: 4.4,
    coverColor1: const Color(0xFF4E342E),
    coverColor2: const Color(0xFF3E2723),
    coverImageUrl: 'assets/images/covers/book_5.jpg',
    content: '''
Pendahuluan: Manusia yang Tidak Istimewa

Sekitar 100.000 tahun yang lalu, Bumi dihuni oleh setidaknya enam spesies manusia yang berbeda. Ada Homo neanderthalensis di Eropa, Homo erectus di Asia, Homo floresiensis di Indonesia, dan lainnya. Namun hari ini, hanya satu spesies yang tersisa: Homo sapiens.

Bagaimana bisa? Apa yang membuat Homo sapiens—manusia bijaksana—menjadi penguasa planet ini? Jawabannya terletak pada kemampuan unik kita: berimajinasi dan bekerja sama secara massal.

Tidak seperti hewan lain, manusia bisa percaya pada hal-hal yang tidak nyata. Uang, negara, hukum, perusahaan, dan sistem ekonomi adalah "fiksi intersubjektif" yang hanya ada karena kita semua percaya padanya. Selembar kertas bernilai karena kita sepakat bahwa ia bernilai. Sebuah perusahaan ada karena kita sepakat bahwa ia ada.

Kemampuan inilah yang memungkinkan ribuan orang asing bekerja sama untuk mencapai tujuan bersama. Dan dari sinilah lahir peradaban manusia.

Perjalanan Homo sapiens dimulai dari Afrika, menyebar ke seluruh dunia, menghabisi spesies manusia lain, dan akhirnya mendominasi planet ini. Buku ini akan mengupas perjalanan luar biasa itu.
''',
  ),
  Book(
    id: 6,
    title: 'Perahu Kertas',
    author: 'Dee Lestari',
    description:
        'Kisah cinta dan perjuangan dua remaja berbakat, Kugy dan Keenan, yang berusaha mengejar impian mereka sambil menghadapi konflik batin dan hubungan yang rumit.',
    category: 'Fiksi',
    year: 2009,
    pageCount: 444,
    rating: 4.2,
    coverColor1: const Color(0xFFAD1457),
    coverColor2: const Color(0xFF880E4F),
    coverImageUrl: 'assets/images/covers/book_6.jpg',
    content: '''
Bab 1: Perkenalan

Kugy adalah seorang gadis dengan imajinasi yang tak terbatas. Ia gemar menulis dongeng dan cerita-cerita pendek yang penuh dengan keajaiban. Rambutnya selalu berantakan, dan ia sering terlihat melamun di sudut taman kampus.

Suatu hari, ia bertemu dengan Keenan, seorang pemuda tampan yang baru kembali dari Belanda. Keenan adalah seorang pelukis berbakat yang sedang mencari inspirasi untuk karya-karyanya. Pertemuan mereka terjadi secara tidak sengaja di perpustakaan kampus.

"Kamu suka buku?" tanya Keenan sambil melihat tumpukan buku di meja Kugy.

"Aku suka cerita," jawab Kugy. "Buku adalah jendela menuju dunia yang tak terbatas."

Keenan tersenyum. "Kalau begitu, kita punya kesamaan. Bagiku, kanvas adalah jendela menuju imajinasi."

Dari situlah persahabatan mereka dimulai. Namun, seperti perahu kertas yang terapung di atas air, hubungan mereka penuh dengan ketidakpastian. Ada banyak rintangan yang harus mereka hadapi: perasaan yang tak terungkapkan, mimpi yang berbeda arah, dan kenyataan hidup yang tak selalu indah.
''',
  ),
  Book(
    id: 7,
    title: 'The Psychology of Money',
    author: 'Morgan Housel',
    description:
        'Buku yang membahas hubungan unik antara manusia dan uang, serta bagaimana psikologi seringkali lebih penting daripada pengetahuan teknis dalam mengelola keuangan.',
    category: 'Non-Fiksi',
    year: 2020,
    pageCount: 256,
    rating: 4.5,
    coverColor1: const Color(0xFF2E7D32),
    coverColor2: const Color(0xFF1B5E20),
    coverImageUrl: 'assets/images/covers/book_7.jpg',
    content: '''
Pendahuluan: Lebih dari Sekadar Angka

Mengelola uang sebenarnya tidak ada hubungannya dengan kecerdasan matematika. Jika Anda lulus SMA, Anda sudah memiliki kemampuan matematika dasar yang cukup untuk mengelola keuangan. Lalu mengapa masih banyak orang pintar yang gagal dalam hal uang?

Jawabannya sederhana: mengelola uang lebih tentang psikologi daripada matematika.

Dua orang dengan kecerdasan yang sama bisa mengambil keputusan keuangan yang berbeda, hanya karena pengalaman hidup mereka berbeda. Seseorang yang tumbuh di masa inflasi akan punya pandangan berbeda tentang uang dibanding seseorang yang tumbuh di masa ekonomi stabil.

Buku ini tidak akan mengajarkan Anda cara menghitung return investasi atau cara memilih saham. Buku ini akan membahas bagaimana Anda bersikap terhadap uang—sebuah topik yang jarang dibahas di sekolah-sekolah bisnis.

Kekayaan bukan tentang seberapa banyak uang yang Anda hasilkan, tapi seberapa banyak yang Anda simpan. Dan kemampuan menabung lebih ditentukan oleh sikap Anda daripada pendapatan Anda. Inilah paradoks yang akan kita jelajahi.
''',
  ),
  Book(
    id: 8,
    title: 'Ronggeng Dukuh Paruk',
    author: 'Ahmad Tohari',
    description:
        'Kisah kehidupan Srintil, seorang penari ronggeng di sebuah desa kecil, yang menghadapi pergulatan antara tradisi, cinta, dan perubahan sosial di Indonesia.',
    category: 'Fiksi',
    year: 1982,
    pageCount: 408,
    rating: 4.3,
    coverColor1: const Color(0xFF5D4037),
    coverColor2: const Color(0xFF3E2723),
    coverImageUrl: 'assets/images/covers/book_8.jpg',
    content: '''
Bab 1: Dukuh Paruk

Dukuh Paruk adalah sebuah desa kecil yang sunyi di Jawa Tengah. Penduduknya hidup sederhana sebagai petani dan buruh tani. Mereka percaya pada tradisi dan roh-roh leluhur. Dan mereka memiliki seorang ronggeng—penari tradisional yang menjadi kebanggaan desa.

Srintil adalah ronggeng Dukuh Paruk. Ia mulai menari sejak usia belia. Gerakannya lemah gemulai, matanya tajam, dan senyumnya memikat. Setiap kali ia menari, semua mata tertuju padanya.

Namun, hidup sebagai ronggeng tidaklah mudah. Srintil harus menghadapi pandangan miring dari masyarakat. Ia dianggap rendah, bahkan hina. Namun, ia tidak punya pilihan. Menjadi ronggeng adalah takdirnya, warisan dari keluarganya.

Di tengah semua itu, ada Rasus, sahabat kecil Srintil yang diam-diam mencintainya. Rasus adalah seorang pemuda desa yang sederhana. Ia tidak suka melihat Srintil menari untuk lelaki lain. Tapi ia tak berdaya. Cinta mereka terhalang oleh tradisi dan status sosial.

Dukuh Paruk menyimpan banyak cerita. Cerita tentang cinta, pengorbanan, dan pergulatan antara tradisi dan modernitas.
''',
  ),
  Book(
    id: 9,
    title: 'Think and Grow Rich',
    author: 'Napoleon Hill',
    description:
        'Klasik pengembangan diri yang mengungkapkan rahasia sukses berdasarkan wawancara dengan orang-orang terkaya di zamannya. Prinsip-prinsipnya masih relevan hingga kini.',
    category: 'Non-Fiksi',
    year: 1937,
    pageCount: 288,
    rating: 4.1,
    coverColor1: const Color(0xFFB8860B),
    coverColor2: const Color(0xFF8B6508),
    coverImageUrl: 'assets/images/covers/book_9.jpg',
    content: '''
Pendahuluan: Pria yang "Berpikir" Menjadi Kaya

Buku ini lahir dari sebuah misi. Pada tahun 1908, seorang pria muda bernama Napoleon Hill diutus oleh Andrew Carnegie—salah satu orang terkaya di Amerika—untuk mewawancarai 500 orang sukses dan menemukan formula kesuksesan.

Butuh waktu 20 tahun bagi Hill untuk menyelesaikan misinya. Ia mewawancarai Henry Ford, Thomas Edison, Theodore Roosevelt, Alexander Graham Bell, dan banyak lagi. Hasilnya adalah buku yang Anda pegang sekarang.

Prinsip pertama dan terpenting adalah: apa pun yang bisa Anda pikirkan dan yakini, bisa Anda capai. Pikiran adalah hal yang paling kuat di alam semesta. Jika Anda berpikir Anda miskin, Anda akan miskin. Jika Anda berpikir Anda kaya, Anda akan kaya.

Namun, berpikir saja tidak cukup. Anda harus memiliki keinginan yang membara—sebuah obsesi yang tak pernah padam. Keinginan inilah yang akan mendorong Anda melewati semua rintangan.

Enam belas prinsip dalam buku ini bukanlah teori. Mereka adalah hukum-hukum universal yang telah terbukti oleh orang-orang sukses sepanjang sejarah. Buku ini akan mengubah cara Anda berpikir tentang uang, kesuksesan, dan kehidupan.
''',
  ),
  Book(
    id: 10,
    title: 'Pulang',
    author: 'Tere Liye',
    description:
        'Kisah tentang Bujang, seorang anak yang dibesarkan di perantauan dan harus pulang ke kampung halamannya untuk menghadapi masa lalu dan rahasia keluarga yang selama ini tersembunyi.',
    category: 'Fiksi',
    year: 2015,
    pageCount: 400,
    rating: 4.4,
    coverColor1: const Color(0xFF283593),
    coverColor2: const Color(0xFF1A237E),
    coverImageUrl: 'assets/images/covers/book_10.jpg',
    content: '''
Bab 1: Perjalanan Pulang

Kereta api melaju pelan memasuki stasiun kota kecil itu. Bujang duduk di dekat jendela, menatap hamparan sawah yang mulai menguning. Sudah sepuluh tahun ia meninggalkan kampung halamannya. Sepuluh tahun sejak ia pergi merantau ke Jakarta.

Sekarang ia pulang. Bukan karena rindu. Bukan karena liburan. Ia pulang karena ayahnya meninggal.

"Bang, kita sudah sampai," kata adik perempuannya, Sari, yang duduk di sampingnya.

Bujang mengangguk. Ia mengambil koper kecilnya dan turun dari kereta. Udara kampung terasa berbeda. Lebih segar, lebih tenang, namun entah mengapa hatinya terasa berat.

Sepanjang perjalanan menuju rumah, Bujang bertemu banyak wajah lama. Ada Pak RT yang sudah beruban, Bu Tini yang jualan gorengan di pinggir jalan, dan teman-teman masa kecilnya yang kini sudah berkeluarga.

"Bujang! Kowe bali!" seru seseorang.

Ia tersenyum, meskipun hatinya perih. Rumah masa kecilnya kini terlihat tua dan usang. Catnya mengelupas. Halamannya penuh rumput liar. Dan di dalam rumah itu, terbaring ayahnya untuk terakhir kalinya.

Pulang bukan sekadar kembali ke tempat asal. Pulang adalah menghadapi masa lalu yang selama ini ia lari darinya.
''',
  ),
  Book(
    id: 11,
    title: 'The Alchemist',
    author: 'Paulo Coelho',
    description:
        'Kisah inspiratif seorang gembala Andalusia yang bermimpi menemukan harta karun di Piramida Mesir. Sebuah perjalanan spiritual tentang mengikuti mimpi dan mendengar panggilan hati.',
    category: 'Fiksi',
    year: 1988,
    pageCount: 197,
    rating: 4.3,
    coverColor1: const Color(0xFF00838F),
    coverColor2: const Color(0xFF006064),
    coverImageUrl: 'assets/images/covers/book_11.jpg',
    content: '''
Pendahuluan: Legenda Pribadi

Santiago, seorang gembala muda dari Andalusia, Spanyol, memiliki mimpi yang sama berulang kali. Dalam mimpinya, seorang anak membawanya ke Piramida Mesir dan berkata, "Di sinilah harta karun itu berada."

Ia menceritakan mimpinya kepada seorang wanita tua yang bisa menafsirkan mimpi. "Kamu harus pergi ke Piramida," kata wanita itu. "Harta karun itu nyata."

Santiago ragu. Ia hanyalah seorang gembala sederhana. Bagaimana mungkin ia bisa pergi ke Mesir? Namun, di dalam hatinya, suara kecil terus berbisik, "Ikuti mimpimu."

Dalam perjalanannya, Santiago bertemu dengan berbagai orang: seorang raja tua yang bijaksana, seorang pedagang kristal yang kehilangan mimpinya, dan seorang alkemis yang mengajarinya arti kehidupan.

"Apa itu Legenda Pribadi?" tanya Santiago kepada raja tua itu.

"Itu adalah takdir yang telah ditentukan untukmu," jawab raja itu. "Setiap orang, ketika masih muda, tahu apa Legenda Pribadinya. Namun, seiring waktu, kekuatan dunia membuat mereka melupakannya. Tapi jika kamu mengikuti mimpimu, seluruh alam semesta akan membantumu."
''',
  ),
  Book(
    id: 12,
    title: 'Sebuah Seni untuk Bersikap Bodo Amat',
    author: 'Mark Manson',
    description:
        'Pendekatan segar dan tidak konvensional tentang bagaimana menjalani hidup yang baik dengan memilih hal-hal yang benar-benar penting untuk dipedulikan.',
    category: 'Non-Fiksi',
    year: 2016,
    pageCount: 256,
    rating: 4.0,
    coverColor1: const Color(0xFFE65100),
    coverColor2: const Color(0xFFBF360C),
    coverImageUrl: 'assets/images/covers/book_12.jpg',
    content: '''
Bab 1: Jangan Berusaha

Charles Bukowski pernah menulis: "Kebanyakan orang menjalani hidup mereka dengan kegelisahan yang luar biasa. Mereka ingin tahu apa arti hidup ini. Mereka lupa bahwa mereka hanya perlu bersikap bodo amat pada banyak hal."

Saya (Mark Manson) tidak akan mengklaim bahwa buku ini bisa membuat Anda sukses, kaya, atau bahagia. Sebaliknya, buku ini akan mengatakan: Anda tidak perlu menjadi luar biasa. Anda tidak perlu menjadi pemenang. Anda hanya perlu jujur pada diri sendiri.

Budaya kita saat ini terobsesi dengan positivitas. Kita diajarkan untuk selalu tersenyum, selalu bersyukur, dan selalu berpikir positif. Tapi saya pikir ini adalah kebohongan. Terkadang hidup itu memang buruk. Terkadang kita memang gagal. Dan itu tidak apa-apa.

Kuncinya bukanlah menghindari masalah, tapi memilih masalah yang TEPAT untuk diperjuangkan. Kita tidak bisa menghindari rasa sakit, tapi kita bisa memilih rasa sakit yang berarti.

Jadi, bersikap "bodo amat" bukan berarti acuh tak acuh. Ini tentang berani memedulikan hal-hal yang benar-benar penting, dan berani mengabaikan hal-hal yang tidak penting.
''',
  ),
  Book(
    id: 13,
    title: 'Dilan: Dia adalah Dilanku Tahun 1990',
    author: 'Pidi Baiq',
    description:
        'Kisah cinta remaja antara Dilan dan Milea di kota Bandung tahun 1990. Novel ringan yang memadukan humor, romansa, dan kehidupan sekolah yang khas.',
    category: 'Fiksi',
    year: 2014,
    pageCount: 332,
    rating: 4.1,
    coverColor1: const Color(0xFF6A1B9A),
    coverColor2: const Color(0xFF4A148C),
    coverImageUrl: 'assets/images/covers/book_13.jpg',
    content: '''
Awal Cerita

Namaku Milea. Aku pindah ke Bandung pada tahun 1990 karena ayahku dipindahtugaskan. Bandung adalah kota yang asing bagiku. Aku tidak punya teman. Tidak kenal siapa-siapa.

Hari pertama di SMA Negeri 1 Bandung, aku duduk di bangku paling depan. Suasana kelas ramai. Anak-anak bergurau dan tertawa. Aku merasa canggung.

Lalu seorang anak laki-laki masuk ke kelas dengan santainya. Ia memakai jaket biru, rambutnya agak panjang, dan ia tersenyum percaya diri. Ia berjalan ke arahku dan berkata:

"Milea, kamu cantik. Tapi aku belum kenal kamu."

Aku terkejut. Siapa orang ini? Berani sekali.

"Itu Dilan," bisik teman sebangkuku. "Dia terkenal di sekolah ini. Anak geng motor. Sering berkelahi."

Dari situlah semuanya dimulai. Dilan memang berbeda dari laki-laki yang pernah kutemui. Ia romantis, tapi caranya aneh. Ia pemberani, tapi terkadang konyol.

"Kalau kamu mau, aku akan jadi pangeranmu," katanya suatu hari.

"Pangeran?"

"Iya. Pangeran yang datang dengan motor vespa, bukan kuda putih."

Aku tertawa. Dilan selalu bisa membuatku tertawa. Dan perlahan, aku jatuh cinta padanya.
''',
  ),
  Book(
    id: 14,
    title: 'Homo Deus',
    author: 'Yuval Noah Harari',
    description:
        'Lanjutan dari Sapiens, buku ini meramalkan masa depan umat manusia di tengah perkembangan teknologi, AI, dan bioteknologi yang semakin maju.',
    category: 'Non-Fiksi',
    year: 2015,
    pageCount: 448,
    rating: 4.3,
    coverColor1: const Color(0xFF37474F),
    coverColor2: const Color(0xFF263238),
    coverImageUrl: 'assets/images/covers/book_14.jpg',
    content: '''
Pendahuluan: Manusia Baru

Selama ribuan tahun, umat manusia menghadapi tiga ancaman besar: kelaparan, wabah penyakit, dan perang. Kini, untuk pertama kalinya dalam sejarah, kita hampir berhasil mengatasi ketiganya.

Orang mati karena usia tua, bukan karena kelaparan. Pandemi bisa dikendalikan. Perang besar antar negara semakin jarang terjadi. Lalu, apa yang akan kita lakukan selanjutnya?

Menurut Yuval Noah Harari, abad ke-21 akan menjadi abad di mana manusia berusaha menjadi dewa—Homo Deus. Kita akan berusaha menaklukkan kematian, menciptakan kebahagiaan abadi, dan meng-upgrade diri kita menjadi makhluk yang lebih sempurna.

Bioteknologi, kecerdasan buatan, dan rekayasa genetika akan mengubah apa artinya menjadi manusia. Bayangkan: Anda bisa memperpanjang usia hingga 150 tahun. Anda bisa mendesain bayi Anda dengan gen-gen unggul. Anda bisa mengunggah kesadaran Anda ke komputer.

Namun, semua kemajuan ini datang dengan harga. Ketidaksetaraan akan semakin parah. Pekerjaan akan hilang digantikan AI. Dan mungkin, yang paling menakutkan, manusia akan menjadi tidak relevan.

Selamat datang di masa depan. Masa depan yang akan kita ciptakan sendiri.
''',
  ),
  Book(
    id: 15,
    title: 'Negeri 5 Menara',
    author: 'Ahmad Fuadi',
    description:
        'Kisah inspiratif enam santri dari berbagai daerah yang bertemu di pesantren dan bersama-sama mengejar mimpi besar mereka. Tentang persahabatan, disiplin, dan kekuatan doa.',
    category: 'Fiksi',
    year: 2009,
    pageCount: 424,
    rating: 4.2,
    coverColor1: const Color(0xFF00695C),
    coverColor2: const Color(0xFF004D40),
    coverImageUrl: 'assets/images/covers/book_15.jpg',
    content: '''
Bab 1: Kamar 5

Namaku Alif. Aku lahir di sebuah desa kecil di pinggiran Danau Maninjau, Sumatera Barat. Sejak kecil, aku bermimpi menjadi orang besar. Ayahku seorang petani, ibuku ibu rumah tangga. Mereka sederhana, tapi mereka mengajarkanku arti mimpi.

Setelah lulus SMP, aku dikirim ke Pondok Madani (PM), sebuah pesantren modern di Jawa Timur. Awalnya aku tidak ingin pergi. Aku ingin sekolah di kota, seperti teman-temanku. Tapi ibuku berkata, "Alif, ilmu tanpa agama itu buta. Agama tanpa ilmu itu lumpuh."

Di pesantren, aku ditempatkan di Kamar 5. Kamar itu dihuni oleh enam orang: aku (Alif) dari Sumatera, Raja dari Medan, Dulmajid dari Surabaya, Atang dari Bandung, Baso dari Makassar, dan Said dari Jember. Enam orang dari enam daerah berbeda.

Setiap malam, setelah salat Isya, kami duduk melingkar di kamar. Kami berbicara tentang mimpi-mimpi kami. Raja ingin menjadi pengusaha sukses. Dulmajid ingin jadi guru. Atang ingin jadi seniman. Baso ingin jadi politisi. Said ingin jadi kyai. Dan aku ingin jadi penulis.

"Kita sudah bersatu di sini," kata Raja suatu malam. "Modal kita besar. Kita punya niat, doa orang tua, dan ilmu. Man Jadda Wa Jada—siapa yang bersungguh-sungguh akan berhasil."
''',
  ),
];
