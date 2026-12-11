// KeyCircle connection settings. The publishable key is meant to be public: every table is protected by
// row-level security, and people filling in the form can only reach their own record through its private link.
window.KC = {
  url: "https://atfzkxdkijacfkfnrphq.supabase.co",
  key: "sb_publishable_rrjRtllEO1K365jCtj6uaw_3rZSytkJ",
  joinBase: "https://buildfromideas.ai/keycircle/join?t=",
  qrBase: "https://atfzkxdkijacfkfnrphq.supabase.co/functions/v1/kc-qr?t=",
};
window.KC.client = function () {
  return window.supabase.createClient(window.KC.url, window.KC.key);
};
window.KC.esc = function (s) {
  return String(s == null ? "" : s).replace(/[&<>"']/g, function (c) {
    return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c];
  });
};
window.KC.MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
window.KC.INTERESTS = ["Movies", "Cricket", "Football / NFL", "Soccer", "Basketball", "Baseball", "Golf", "Tennis", "Music",
  "Theatre", "Fine dining", "Wine", "Coffee", "Travel", "Wellness & spa", "Reading", "Outdoors", "Family time"];
