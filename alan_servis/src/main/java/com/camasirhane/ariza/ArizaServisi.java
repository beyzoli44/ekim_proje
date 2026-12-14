package com.camasirhane.ariza;

import com.camasirhane.kullanici.KullaniciRolu;
import com.camasirhane.kullanici.OturumServisi;
import com.camasirhane.makine.MakineDurumServisi;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.validation.annotation.Validated;

/** Arıza ve bakım kayıtlarını makine durum geçişiyle aynı transaction içinde işler. */
@Service
@Validated
public class ArizaServisi {

    private final OturumServisi oturumlar;
    private final MakineDurumServisi makineDurumlari;
    private final ArizaKayitlari kayitlar;

    public ArizaServisi(OturumServisi oturumlar, MakineDurumServisi makineDurumlari, ArizaKayitlari kayitlar) {
        this.oturumlar = oturumlar;
        this.makineDurumlari = makineDurumlari;
        this.kayitlar = kayitlar;
    }

    @Transactional
    public ArizaCevabi arizaAc(String authorization, @NotNull @Valid ArizaIstegi istek) {
        var kimlik = oturumlar.kimlikGetir(authorization);
        kimlik.rolDogrula(KullaniciRolu.OGRENCI);

        // Kilit olmadan eşzamanlı iki istek de makineyi BOS görür ve iki açık arıza oluşur.
        // Kilitten sonra okunan durum, önceki işlemin commit ettiği güncel durumdur.
        kayitlar.makineyiKilitle(istek.makineId());
        makineDurumlari.arizaAc(istek.makineId(), kimlik.kullaniciId());
        long arizaId = kayitlar.arizaOlustur(istek.makineId(), kimlik.kullaniciId(), istek.aciklama());
        return new ArizaCevabi(arizaId, istek.makineId(), istek.aciklama());
    }

    @Transactional
    public void bakimKaydet(String authorization, @Positive long arizaId, @NotNull @Valid BakimIstegi istek) {
        var kimlik = oturumlar.kimlikGetir(authorization);
        kimlik.rolDogrula(KullaniciRolu.GOREVLI, KullaniciRolu.YONETICI);

        kayitlar.bakimKaydet(arizaId, kimlik.kullaniciId(), istek.aciklama())
                .ifPresent(makineId -> makineDurumlari.bakimKapat(makineId, kimlik.kullaniciId()));
    }

    public record ArizaIstegi(@NotNull @Positive Long makineId, @NotBlank String aciklama) {
    }

    public record BakimIstegi(@NotBlank String aciklama) {
    }

    public record ArizaCevabi(long id, long makineId, String aciklama) {
    }
}
