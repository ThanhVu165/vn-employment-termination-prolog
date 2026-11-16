:- encoding(utf8).
/*  he_thong.pl — TỆP NẠP CHÍNH

    Chạy:   swipl prolog/he_thong.pl
    Rồi:    ?- nap_kich_ban(kb1_an).
            ?- phuong_an(an, PA).            % gõ ; để xem phương án khác
            ?- tu_van(an).
            ?- giai_thich(phuong_an(an, don_phuong(b6))).
            ?- vi_sao_khong(phuong_an(an, cho_thoi_viec(_))).

    Đối chiếu với kiến trúc hệ luật trong sách (mục 5.3):
      Fact Base          : co_so_du_kien.pl + các tệp trong kich_ban + hoi_duoc.pl
      Knowledge Base     : luat.pl
      Inference Engine   : bộ máy suy diễn lùi của Prolog
      Explanation Module : giai_thich.pl (+ dien_giai.pl để ra câu tiếng Việt)
*/

:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(readutil)).
:- use_module(library(error)).

:- dynamic thu_muc_goc/1.

% Ghi lại thư mục gốc của đồ án (để tìm thư mục kich_ban).
:- prolog_load_context(directory, ThuMucProlog),
   file_directory_name(ThuMucProlog, Goc),
   retractall(thu_muc_goc(_)),
   assertz(thu_muc_goc(Goc)).

% Khi xuất ra tệp hoặc ống dẫn (không phải màn hình), luôn ghi UTF-8.
:- (   stream_property(user_output, tty(true))
   ->  true
   ;   set_stream(user_output, encoding(utf8))
   ),
   (   stream_property(user_error, tty(true))
   ->  true
   ;   set_stream(user_error, encoding(utf8))
   ).

:- ensure_loaded(co_so_du_kien).
:- ensure_loaded(hoi_duoc).
:- ensure_loaded(luat).
:- ensure_loaded(dien_giai).
:- ensure_loaded(giai_thich).
:- ensure_loaded(tu_van).
