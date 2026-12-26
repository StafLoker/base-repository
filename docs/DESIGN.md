---
name: <project title>
description: <one-line tagline>
colors:
  primary: "<#hex>"
  neutral-bg: "<#hex>"
typography:
  body:
    fontFamily: "<family, fallback>"
    fontSize: "<1rem>"
    fontWeight: 400
    lineHeight: 1.5
rounded:
  md: "<8px>"
spacing:
  md: "<16px>"
components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.neutral-bg}"
    rounded: "{rounded.md}"
    padding: "<12px 24px>"
---

# Design system: <name>

<!-- Template: fill it from the repo; write TODO(author): <what to confirm> where the repo does not say; delete the comments.
     Format: the DESIGN.md spec (https://github.com/google-labs-code/design.md): the front matter above and the sections below, in this order.
     Front matter: only colors, typography, rounded, spacing and components, and only tokens the project really uses; drop an empty group.
     Name colors by role (oxblood-deep, not blue-800). Components refer to tokens as {colors.primary}.
     Code exists: take the tokens from it (CSS variables, the Tailwind or theme file, the component library) and ask the author only for what code cannot say: the character of the design and its rejections.
     No code yet: write a seed. Keep the sections that are decided, mark the rest [to be resolved during implementation], and say at the top it is a seed.
     Do not repeat PRODUCT.md, and do not restate a token value in prose. -->

## Overview

<The design in one named idea, two or three paragraphs from it outward, and the visual choices that were rejected. End with a short list of key characteristics.>

## Colors

<One sentence on the character of the palette. Then each color by role: its name, value, and where it is used.>

## Typography

<The fonts and what each is for. Then the hierarchy: role, weight, size, line height, and use.>

## Layout

<Grid, container behaviour, density, breakpoints and spacing rhythm, with observed values only.>

## Elevation and depth

<Shadows or tonal layering, or say plainly that the design is flat.>

## Shapes

<Corner radius, borders and the recurring form language.>

## Components

<Each component that exists: a line on its character, its shape, colors, padding, and its hover, focus, active, error and disabled states.>

## Do's and Don'ts

<Rules that come from the existing system or from choices the author confirmed. Start each with **Do** or **Don't** and the exact value.>
