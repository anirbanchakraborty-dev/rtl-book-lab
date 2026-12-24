/* Reference model: 8-bit unsigned saturating add. */
int sat_add(int a, int b) {
    int sum = a + b;
    return sum > 255 ? 255 : sum;
}
