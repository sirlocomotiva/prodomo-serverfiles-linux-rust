import localeInfo, uiScriptLocale

PATH = 'd:/ymir work/ui/public/lock_system/'

WINDOW_WIDTH = 200
WINDOW_HEIGHT = 235

window = {
	'name': 'InventoryProtectedWindow', 'style': ('attach',), 'x': 0, 'y': 0, 'width': WINDOW_WIDTH, 'height': WINDOW_HEIGHT,
	'children': [
		{'name': 'board', 'type': 'board', 'style': ('attach',), 'x': 0, 'y': 0, 'width': WINDOW_WIDTH, 'height': WINDOW_HEIGHT,
			'children': [				
				{'name': 'LockBoardBgTop', 'type': 'image', 'x': 10, 'y': 10, 'image': PATH + 'lock_board_top_bg.png',
					'children': [
						{'name': 'LockBoardBgTopTitle', 'type': 'text', 'x': 90, 'y': 6, 'text': uiScriptLocale.ACTIVATE_PROTECTION, 'text_horizontal_align': 'center', 'color': 0xFF78b9ad},
						
						{'name': 'thinboard_circle', 'type': 'thinboard_circle', 'x': 5, 'y': 27, 'width': 170, 'height': 55,
							'children': [
								{'name': 'LockBoardBgTopDesc0', 'type': 'text', 'x': 85, 'y': 5, 'text': uiScriptLocale.INSERT_PASSWORD_PROTECTION, 'text_horizontal_align': 'center'},
								{'name': 'LockBoardBgTopDesc1', 'type': 'text', 'x': 85, 'y': 5+15*1, 'text': uiScriptLocale.GENERATE_PASSWORD_PROTECTION1, 'text_horizontal_align': 'center'},
								{'name': 'LockBoardBgTopDesc2', 'type': 'text', 'x': 85, 'y': 5+15*2, 'text': uiScriptLocale.GENERATE_PASSWORD_PROTECTION2, 'text_horizontal_align': 'center'},
							],
						},
						
						{'name': 'InputPasswordEmpty', 'type': 'text', 'x': 68, 'y': 90, 'text': 'Parola', 'text_horizontal_align': 'center', 'color': 0xFF474847},
						{'name': 'InputPasswordOpen', 'type': 'editline', 'x': 8, 'y': 90, 'width': 180, 'height': 18, 'input_limit': 6},
						{'name': 'AcceptButton', 'type': 'button', 'x': 130, 'y': 88, 'default_image': PATH + 'accept_btn_01.png', 'over_image': PATH + 'accept_btn_02.png', 'down_image': PATH + 'accept_btn_03.png'},
					],
				},
				
				{'name': 'ChangePasswordBoard', 'type': 'image', 'x': 10, 'y': 10+117, 'image': PATH + 'lock_board_down_bg.png',
					'children': [
						{'name': 'ChangePasswordBoard', 'type': 'text', 'x': 90, 'y': 6, 'text': uiScriptLocale.CHANGE_PASSWORD_PROTECTION, 'text_horizontal_align': 'center', 'color': 0xFF78b9ad},
						
						{'name': 'ChangePasswordInputActualEmpty', 'type': 'text', 'x': 90, 'y': 33, 'text': 'Parola actuala', 'text_horizontal_align': 'center', 'color': 0xFF474847},
						{'name': 'ChangePasswordInputActual', 'type': 'editline', 'x': 8, 'y': 33, 'width': 180, 'height': 18, 'input_limit': 6},
						
						{'name': 'ChangePasswordInputNewEmpty', 'type': 'text', 'x': 90, 'y': 33+22, 'text': 'Parola noua', 'text_horizontal_align': 'center', 'color': 0xFF474847},
						{'name': 'ChangePasswordInputNew', 'type': 'editline', 'x': 8, 'y': 33+22, 'width': 180, 'height': 18, 'input_limit': 6},
						
						{'name': 'ChangePasswordButton', 'type': 'button', 'x': 4, 'y': 75, 'default_image': PATH + 'change_pass_btn_01.png', 'over_image': PATH + 'change_pass_btn_02.png', 'down_image': PATH + 'change_pass_btn_03.png'},
					],
				},
			],
		},
	],
}