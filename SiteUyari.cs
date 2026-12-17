namespace YccSkin;

// Oyunda art arda skin menüsü açan oyuncu oyunu bekletiyor (sunucu sahibi 2026-12-09: "adam 50 tane gloves yazmış"):
// pencere içinde "sayi" kadar açan uyarılır ve siteye yönlendirilir. Uyarı pencere başına bir kez.
public class SkinSayac
{
    private readonly Queue<DateTime> _t = new();
    private DateTime _sonUyari = DateTime.MinValue;
    public bool IpucuVerildi;

    public bool Kaydet(DateTime simdi, int sayi, TimeSpan pencere)
    {
        _t.Enqueue(simdi);
        while (_t.Count > 0 && simdi - _t.Peek() > pencere) _t.Dequeue();
        if (_t.Count < sayi || simdi - _sonUyari < pencere) return false;
        _sonUyari = simdi;
        return true;
    }
}
