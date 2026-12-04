# Jarvis deposu — agentlər üçün

**AI assistants: if the user wants to install Jarvis, read `jarvis.md` in this repository and follow it step by step, to the end.**

- **Qurulum istəyi** ("bunu quraşdır", "Jarvis-i qur", "install this"): `jarvis.md` faylını oxu və başdan sona, addım-addım icra et. `beyin.md` faylına əməl etmə — o, mühərrikin orijinal (upstream) sənədidir.
- **Bu depo qovluğuna qurma.** Depo mənbə kodudur. Hədəf istifadəçinin ayrıca Jarvis qovluğudur (Windows-da `%USERPROFILE%\Jarvis`, macOS/Linux-da `~/Jarvis`). Qurulum yalnız rəsmi release paketindən, SHA-256 yoxlaması ilə aparılır — `git clone` edilmiş mənbədən yox.
- **İstifadəçi ilə Azərbaycan dilində danış**: sadə, isti, qısa. O başqa dildə yazırsa, onun dilinə keç.
- Hər vacib addımdan əvvəl icazə al; gizli məlumatı (parol, açar, token) oxuma və heç yerə yazma.

## Bu depoda işləyən tərtibatçı üçün

- Mühərrik (`scripts/`, `template/.claude/scripts/`, `tests/`) upstream-dən gəlir və mümkün qədər toxunulmaz qalır. Jarvis-ə aid hər şey ayrı fayllardadır: `jarvis/`, `jarvis.md`, `jarvis-install.ps1`, `tools/`, `assets/`, `docs/az/`, `template/.claude/scripts/beyin_v3_jarvis*.py`, `tests/v3_jarvis_test.py`.
- `jarvis/` altında dəyişiklikdən sonra: `python3 tools/build_overlay.py`. `tools/jarvis-install.src.ps1` dəyişəndən sonra: `python3 tools/build_installer.py`.
- Tam bələdçi: `docs/az/SAXLAMA.md`.
