import matplotlib.pyplot as plt
import imageio

img = imageio.v2.imread("outputRGB.ppm")
plt.imshow(img)
plt.show()