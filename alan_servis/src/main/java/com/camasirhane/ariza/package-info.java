/**
 * Arıza ve bakım kayıtları.
 * <p>
 * Öğrenci bir makine için arıza bildirir; {@link com.camasirhane.ariza.ArizaServisi} arıza kaydını
 * ekler ve makineyi State üzerinden {@code ARIZALI} yapar. Görevli veya yönetici bakım kaydettiğinde
 * {@code bakim_kaydet} prosedürü arızayı kapatır ve makine aynı transaction'da {@code BOS} olur.
 * Veritabanı işlemleri {@link com.camasirhane.ariza.ArizaKayitlari} arayüzü üzerinden yapılır.
 * Örnek istek ve cevaplar: {@code arayuz/api/ariza.md}.
 */
package com.camasirhane.ariza;
