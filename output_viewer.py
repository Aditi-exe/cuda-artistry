import matplotlib.pyplot as plt
import imageio

img = imageio.v2.imread("output.pgm")
plt.imshow(img, cmap="grey")
plt.show()