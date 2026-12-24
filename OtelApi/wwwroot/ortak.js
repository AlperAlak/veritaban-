const al = (id) => document.getElementById(id);
const tl = (n) => n == null ? "-" : n.toLocaleString("tr-TR") + " TL";

// Kullanıcının yazdığı metni güvenli hale getirir, içine kod yazılsa bile çalışmaz
const temiz = (yazi) => String(yazi ?? "-").replace(/[&<>"']/g, (k) => `&#${k.charCodeAt(0)};`);

async function api(adres, method = "GET", govde) {
  const cevap = await fetch(adres, {
    method,
    headers: {
      "Content-Type": "application/json",
      Authorization: "Bearer " + sessionStorage.getItem("token")
    },
    body: govde ? JSON.stringify(govde) : undefined
  });
  if (cevap.status === 401 || cevap.status === 403) {
    location.href = "giris.html";
    throw new Error("Giriş gerekli");
  }
  const veri = await cevap.json();
  if (!cevap.ok) throw new Error(veri.mesaj ?? "Bir hata oluştu.");
  return veri;
}

function goster(yazi) {
  al("mesaj").textContent = yazi;
  al("mesaj").classList.remove("d-none");
}

function cikisYap() {
  sessionStorage.removeItem("token");
  location.href = "giris.html";
}