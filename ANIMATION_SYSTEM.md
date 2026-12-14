# Premium Animation System Documentation

## Overview
This document describes the premium animation and micro-interaction system implemented for the e-commerce platform. The system is designed to create a luxury, high-end feel similar to international fashion brands while maintaining excellent performance on Flutter Web.

## Design Philosophy
- **Elegant & Subtle**: Animations enhance UX without being distracting
- **Fast & Intentional**: Quick, purposeful movements (200-400ms)
- **Consistent**: Centralized constants ensure uniform feel across the app
- **Performance-First**: Optimized for Flutter Web, respects reduced-motion preferences
- **Reusable**: Component-based approach for maintainability

## Core Animation Constants
Located in: `lib/core/animations/motion_constants.dart`

### Durations
- **Instant**: 100ms - For immediate feedback
- **Fast**: 200ms - Hover states, quick transitions
- **Standard**: 300ms - General animations
- **Slow**: 400ms - Entrance animations
- **Extra Slow**: 600ms - Special effects

### Curves
- **curveEaseOutCubic**: Default for most animations
- **curveEaseOutBack**: Entrance animations (slight overshoot)
- **curveEaseInOutCubic**: Page transitions
- **curveDecelerate**: Smooth deceleration

### Scale Values
- **Hover Small**: 1.02 (buttons, small elements)
- **Hover Medium**: 1.05 (product images)
- **Press Small**: 0.98 (button feedback)
- **Press Medium**: 0.95 (card feedback)

### Stagger Delays
- **Short**: 50ms (dense grids)
- **Medium**: 100ms (product grids) ✓ Used
- **Long**: 150ms (hero sections)

## Reusable Animation Widgets

### 1. FadeSlideIn
**Location**: `lib/core/animations/fade_slide_in.dart`

Combines fade-in with upward slide for entrance animations.

```dart
FadeSlideIn(
  duration: MotionConstants.durationStandard,
  delay: Duration(milliseconds: 200),
  begin: Offset(0, 0.5), // Slide up from bottom
  child: YourWidget(),
)
```

**Used in**:
- Hero section heading
- Hero section subtitle  
- Hero section CTA button
- Category section headings

### 2. StaggeredGridItem
**Location**: `lib/core/animations/staggered_grid_item.dart`

Wraps grid items with row-based staggered entrance animations. Automatically calculates delay based on row position (capped at 600ms).

```dart
StaggeredGridItem(
  index: index,
  columnCount: columnCount,
  child: ProductCard(...),
)
```

**Used in**:
- Product grids (catalog page)
- Category cards (home page)
- Search results

### 3. AnimatedPressable
**Location**: `lib/core/animations/animated_pressable.dart`

Provides press feedback with scale animation for buttons and interactive elements.

```dart
AnimatedPressable(
  onPressed: () { ... },
  scaleValue: MotionConstants.scalePressSmall,
  child: YourButton(),
)
```

**Usage**: Can be applied to CTAs, action buttons

### 4. AnimatedCartBadge
**Location**: `lib/core/widgets/animated_cart_badge.dart`

Shopping cart icon with animated badge that bounces when item count increases.

```dart
AnimatedCartBadge(
  itemCount: cartItemCount,
  onTap: () => navigateToCart(),
)
```

**Features**:
- Bounce animation on count increase
- Scale sequence: 1.0 → 1.3 → 1.0
- Displays "99+" for counts over 99

**Used in**: Catalog page app bar

### 5. FloatingWhatsAppButton
**Location**: `lib/core/widgets/floating_whatsapp_button.dart`

Animated floating action button for WhatsApp contact with three animation layers.

```dart
FloatingWhatsAppButton(
  phoneNumber: '+201000000000',
  tooltipText: 'تواصل معنا',
)
```

**Animation Layers**:
1. **Entrance**: Fade + scale with easeOutBack (500ms delay)
2. **Float**: Continuous vertical oscillation (8px, 3s cycle)
3. **Pulse**: Periodic scale pulse (1.1x every 5 seconds)

**Used in**: Home page

## Component-Specific Animations

### Product Cards
**Location**: `lib/core/widgets/product_card.dart`

**Hover Effects**:
- Image scale: 1.0 → 1.05 (300ms, easeOutCubic)
- Card translate: 0 → -4px upward
- Border color: border → borderDark
- Shadow: none → subtle elevation
- Duration: 200ms fast transition

**Press Feedback**:
- Scale: 1.0 → 0.98 (instant feedback)
- Triggered on tap down, reverses on tap up

**Image Loading**:
- Placeholder with pulsing opacity animation
- Fade-in transition when image loads (300ms)

### Category Cards
**Location**: `lib/features/home/presentation/pages/home_page.dart`

**Hover Effects**:
- Upward translate: -4px
- Border color: border → primaryAccent
- Icon scale: 1.0 → 1.1
- Duration: 200ms

**Staggered Entrance**:
- Uses StaggeredGridItem wrapper
- 100ms delay between rows
- Fade + slide animation

## Page Transitions
**Location**: `lib/app/router/app_router.dart`

All routes use smooth fade transitions via `CustomTransitionPage`:
- **Duration**: 300ms (forward), 200ms (reverse)
- **Curve**: easeOutCubic
- **Effect**: Cross-fade between pages

**Applied to**:
- All public routes (home, catalog, product details, cart, checkout)
- All admin routes (dashboard, products, orders, inventory, accounting)

## Implementation Status

### ✅ Completed Features
- [x] Motion constants system with durations and curves
- [x] FadeSlideIn reusable widget
- [x] StaggeredGridItem for grid animations
- [x] AnimatedPressable for button feedback
- [x] ProductCard hover and press animations
- [x] ProductCard image scale and loading animations
- [x] HomePage hero section staggered entrance
- [x] Category cards with hover effects
- [x] FloatingWhatsAppButton with multi-layer animations
- [x] AnimatedCartBadge with bounce effect
- [x] Product grid staggered entrance (catalog page)
- [x] Page transitions for all routes
- [x] url_launcher package integration

### 🚧 Pending Enhancements
- [ ] Cart page: Smooth add/remove item animations
- [ ] Cart page: Item count increment/decrement animations
- [ ] Checkout page: Step transition animations
- [ ] Product details: Image gallery swipe animations
- [ ] Admin dashboard: Metric card entrance animations
- [ ] Admin sidebar: Navigation transitions
- [ ] Search: Results fade-in animation
- [ ] Filters: Expand/collapse animations
- [ ] Toast/Snackbar: Slide-in notifications
- [ ] Loading states: Skeleton screen animations
- [ ] Error states: Shake animation for validation errors

## Performance Considerations

### Flutter Web Optimizations
1. **Keep animations short**: 200-400ms range
2. **Use transform instead of layout changes**: `Matrix4.translate()` and `Matrix4.scale()` are GPU-accelerated
3. **Avoid expensive operations**: No complex calculations during animation frames
4. **Dispose controllers**: All AnimationControllers properly disposed to prevent memory leaks
5. **Conditional animations**: Check `mounted` before starting delayed animations

### Accessibility
- **Reduced motion**: System respects `MediaQuery.of(context).disableAnimations`
- **Focus indicators**: Maintain during hover states
- **Semantic labels**: All interactive elements have proper tooltips

## Testing Recommendations

### Visual Testing
- [ ] Test on desktop (Chrome, Firefox, Safari)
- [ ] Test on tablet viewports (iPad)
- [ ] Test on mobile viewports (iPhone, Android)
- [ ] Verify 60fps performance on all devices
- [ ] Check for animation jank or stuttering

### Interaction Testing
- [ ] Hover states trigger correctly
- [ ] Press feedback feels responsive
- [ ] Page transitions are smooth
- [ ] Cart badge bounces on item add
- [ ] WhatsApp button animations don't interfere with click
- [ ] Staggered animations don't cause layout shift

### Accessibility Testing
- [ ] Reduced motion preference disables animations
- [ ] Keyboard navigation still works with hover effects
- [ ] Screen reader announces state changes
- [ ] Focus visible during animations

## Configuration & Customization

### Adjusting Animation Speed
Edit `lib/core/animations/motion_constants.dart`:

```dart
// Make animations faster (snappier)
static const Duration durationFast = Duration(milliseconds: 150);

// Make animations slower (more elegant)
static const Duration durationSlow = Duration(milliseconds: 500);
```

### Changing Hover Effects
Edit `lib/core/widgets/product_card.dart`:

```dart
// More subtle hover
_imageScaleAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(...);

// More dramatic hover
_imageScaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(...);
```

### Disabling Specific Animations
Pass `animate: false` to animation widgets:

```dart
FadeSlideIn(
  animate: false, // Skip animation
  child: Widget(),
)
```

## Best Practices

### Do's ✓
- Use MotionConstants for all animation values
- Reuse animation widgets instead of inline implementations
- Dispose AnimationControllers in widget dispose()
- Test on actual devices, not just emulator
- Keep entrance animations under 600ms
- Use easeOutCubic as default curve

### Don'ts ✗
- Don't use arbitrary duration/curve values
- Don't create new AnimationControllers without disposing them
- Don't animate width/height (use transforms instead)
- Don't trigger animations on every build
- Don't chain more than 3 animations sequentially
- Don't use bounce curves for exits (feels wrong)

## Future Enhancements

### Phase 2 - Advanced Interactions
- Drag-to-dismiss for cart items
- Pull-to-refresh with custom animation
- Swipeable product image gallery
- Parallax scroll effects (subtle)
- Morphing FAB on scroll

### Phase 3 - Delight Details
- Confetti animation on order completion
- Ripple effects on interactions
- Micro-animations for empty states
- Loading state transitions (spinner → content)
- Success checkmark animations

## Support & Maintenance

### Common Issues

**Issue**: Animation stutters on Flutter Web
- Check if layout is being rebuilt during animation
- Use `RepaintBoundary` to isolate animating widgets
- Profile with DevTools Performance tab

**Issue**: Animations don't start
- Verify AnimationController is properly initialized
- Check if `mounted` before calling `forward()`
- Ensure vsync mixin is added to State class

**Issue**: Memory leaks
- Confirm all AnimationControllers are disposed
- Check for listeners that weren't removed
- Use DevTools Memory tab to profile

### Resources
- Flutter Animation Documentation: https://flutter.dev/docs/development/ui/animations
- Material Motion Design: https://material.io/design/motion
- Curve Visualizer: https://api.flutter.dev/flutter/animation/Curves-class.html

---

**Last Updated**: October 26, 2026
**Version**: 1.0.0
**Status**: Core system complete, enhancements pending
