"""Rebuild the nonmusical Foley layers from seeded noise and transients."""
from array import array
from math import cos, exp, pi, sin, tanh, tau
from pathlib import Path
from random import Random
import sys
import wave

ROOT = Path(__file__).resolve().parents[1] / "assets/audio/sfx"
RATE = 24000


def render(name, seconds, synth):
    rng = Random(8596)
    count = int(RATE * seconds)
    samples = array("h")
    for n in range(count):
        t = n / RATE
        fade = min(1.0, n / 36, (count - n - 1) / 550)
        value = synth(t, rng.uniform(-1, 1)) * fade
        samples.append(round(29400 * tanh(value)))
    save(name, samples)


def save(name, samples):
    if sys.byteorder != "little":
        samples.byteswap()
    with wave.open(str(ROOT / (name + ".wav")), "wb") as file:
        file.setparams((1, 2, RATE, 0, "NONE", "PCM"))
        file.writeframes(samples.tobytes())


def switch(t, air):
    # Pressure on a spring-loaded key, then the softer end stop.
    value = 0.
    for onset, force in ((0., .86), (.023, .51)):
        q = t - onset
        if q >= 0:
            value += force * (air*.79*exp(-325*q)
                              + .42*sin(tau*(801*q - 6200*q*q))*exp(-171*q)
                              + .35*sin(tau*343*q)*exp(-108*q))
    return value


def link(t, air):
    # A detent click, falling glass droplet and wet rim.
    return (air * 0.41 * exp(-590 * t)
            + 0.31 * sin(tau * (920 * t - 3410 * t*t)) * exp(-46 * t)
            + 0.23 * sin(1733 * t) * exp(-92 * t))


def parry(t, air):
    return (air * 0.52 * exp(-37 * t) + 0.28 * sin(tau * (330*t + 710*t*t)) * exp(-13*t)
            + sum(0.13 * cos(tau*f*t) * exp(-12*t) for f in (771, 1266, 2213))
            + sin(535*t) * 0.7 * exp(-28*t))


def surge(t, air):
    if t < 0.108:
        return (sin(tau * (121*t + 2347*t*t)) * 0.35 + air * 0.11) * (t/.108)**1.5
    t -= 0.108
    return (sin(tau * (76*t + 2.4*(1-exp(-38*t)))) * 1.21 * exp(-11*t)
            + air * (0.18 + 0.74 * exp(-62*t)) * exp(-6*t)
            + 0.35 * sin(1200*t + sin(450*t)*3.1) * exp(-16*t))


def collar(t, air):
    # Two strikes of the same small brass shell. Closely spaced partials
    # produce a short, rattling decay the player can pick out through rain.
    value = 0.0
    for start, weight in ((0, .66), (.087, 1.0)):
        s = t - start
        if s < 0:
            continue
        value += weight * (air * .31 * exp(-146*s)
                           + .17*sin(tau*1478*s)*exp(-6.3*s)
                           + .13*sin(tau*1496*s)*exp(-7.3*s)
                           + .08*sin(tau*3455*s)*exp(-14*s)
                           + .072*sin(tau*5241*s)*exp(-23*s))
    return value


def carriage(t, air):
    # Brake release, the hiss of a pneumatic slide and rubber bumpers.
    v = 0.
    for when, level in ((0., .62),(.128,.32),(.306,.42),(1.251,.81),(1.322,.29)):
        s = t - when
        if s >= 0:
            v += level*(air*.45*exp(-92*s)
                        + .59*sin(tau*(82*s+1.6*(1.-exp(-36*s))))*exp(-19*s)
                        + .17*sin(tau*543*s)*exp(-17*s)
                        + .09*sin(tau*1469*s)*exp(-13*s))
    if t >= .22:
        s = t - .22
        v += air * .25*(1.-exp(-62*s))*exp(-5.3*s)
    if .34 < t < 1.26:
        u = (t-.34)/.92
        rot = tau * (78.*u + 128*u*u - 81*u*u*u)
        wheel = sin(rot + .19*sin(rot*1.83))
        v += (air*(.086+.043*cos(rot*.16)) + .096*wheel + .053*sin(rot*3.114))*sin(pi*u)**.64
    return v


def rain():
    # Band-limited, slowly gusting rain with isolated impacts on metal.
    rng = Random(2709)
    length = RATE * 9
    buf = [0.0] * length
    near = far = 0.0
    for i in range(length):
        air = rng.uniform(-1, 1)
        near += 0.28 * (air - near)
        far += 0.021 * (air - far)
        gust = 0.89 + 0.084 * sin(tau*i/length) + 0.06*cos(3*tau*i/length)
        buf[i] = (0.54*near - 0.4*far + 0.062*air) * gust
    for _ in range(1176):
        start = rng.randrange(length)
        freq = rng.uniform(830, 4600)
        amount = rng.random()**3 * 0.41
        for j in range(490):
            t = j/RATE
            buf[(start+j) % length] += amount * exp(-235*t) * (
                rng.uniform(-1, 1) * 0.52 + 0.56 * sin(freq*t*tau))
    save("quay", array("h", (round(29200*tanh(v)) for v in buf)))


if __name__ == "__main__":
    render("switch", .081, switch)
    render("link", .126, link)
    render("parry", .37, parry)
    render("surge", .71, surge)
    render("collar", .81, collar)
    render("carriage", 1.73, carriage)
    rain()
