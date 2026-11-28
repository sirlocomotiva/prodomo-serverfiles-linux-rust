ROOT_PATH = "d:/ymir work/ui/interface/intro_design/loading/{}"

window = {
	"name" : "LoadingWindow",
	
	"x" : 0, "y" : 0,
	"width" : SCREEN_WIDTH, "height" : SCREEN_HEIGHT,
	
	"children" :
	[
		{
			"name" : "BackGround", "type" : "expanded_image",
			
			"x" : 0, "y" : 0, "x_scale" : (float(SCREEN_WIDTH) / 1920.0), "y_scale" : (float(SCREEN_HEIGHT) / 1080.0),
			"image" : ROOT_PATH.format("background.jpg"),
		},
	],
}
