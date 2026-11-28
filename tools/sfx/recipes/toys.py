"""Course toys: spring rail sproing, jump pad whee + landing thup, spinner knock."""

from synth import Mix, note_hz


def sproing(rng):
    # Trampoline: a springy upward glide with a fading warble, plus a soft marimba note.
    # Musical (G4); the game climbs the scale per hit, shared with bumpers.
    m = Mix(rng)
    f = note_hz(0)
    m.tone(f * 0.4, to=f * 1.0, glide=0.05, decay=0.12, gain=0.26, type="triangle", reverb=0.1)
    gain = 0.16
    for k in range(4):
        m.tone(f * 0.92, to=f * 1.1, glide=0.03, decay=0.05, gain=gain, when=0.05 + k * 0.055, reverb=0.2)
        gain *= 0.62
    m.marimba(f, gain=0.18)
    return m.render()


def whee(rng):
    # Jump pad launch: a quick rising whoosh and a bright rising glide (picslide lift(), bigger).
    m = Mix(rng)
    s = rng.uniform(0.97, 1.03)
    m.tone(180 * s, to=110 * s, glide=0.04, decay=0.06, gain=0.25, type="triangle", reverb=0.05)
    m.tone(420 * s, to=1250 * s, glide=0.22, decay=0.28, gain=0.22, reverb=0.25)
    m.noise_burst(dur=0.28, gain=0.1, f_from=600, f_to=3200, q=1.4, reverb=0.3)
    return m.render()


def thup(rng):
    # Landing: a soft low thock with a dull puff, gentler than a wall.
    m = Mix(rng)
    s = rng.uniform(0.92, 1.08)
    m.tone(190 * s, to=95 * s, glide=0.05, decay=0.08, gain=0.32, type="triangle", reverb=0.06)
    m.noise_burst(dur=0.07, gain=0.08, f_from=900 * s, f_to=300 * s, q=0.8, reverb=0.05)
    return m.render()


def knock(rng):
    # Spinner arm: a hollow wooden knock, rounder and a touch lower than a wall.
    m = Mix(rng)
    s = rng.uniform(0.93, 1.07)
    m.tone(330 * s, to=170 * s, glide=0.05, decay=0.1, gain=0.36, type="triangle", reverb=0.12)
    m.tone(660 * s, decay=0.04, gain=0.08, reverb=0.08)
    m.noise_burst(dur=0.04, gain=0.08, f_from=1800 * s, f_to=700 * s, q=1.0, reverb=0.05)
    return m.render()


SOUNDS = {
    "sproing": (sproing, 2),
    "whee": (whee, 3),
    "thup": (thup, 3),
    "knock": (knock, 4),
}
