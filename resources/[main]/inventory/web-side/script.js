window.addEventListener("message", function (_0x5be0f8) {
  switch (_0x5be0f8.data.action) {
    case "Open":
      Backpack();
      document.getElementById("peso").innerHTML = "<span style='color: #ffffff;'>" + _0x5be0f8.data.weight + "</span> <span style='color: #1481a5;'>| " + _0x5be0f8.data.weightBackpack + " KG</span>";

      // Forçar reflow antes de mostrar
      const inventory = $(".inventory")[0];
      if (inventory) {
        void inventory.offsetHeight;
      }

      requestAnimationFrame(() => {
        $(".inventory").css('display', "flex");
      });
      break;
    case 'Close':
      $(".inventory").css('display', "none");
      $(".ui-tooltip").hide();
      break;
    case "Backpack":
      Backpack();
      break;
  }
});

$(document).ready(function () {
  document.onkeyup = _0x35196b => {
    if (_0x35196b.key === "Escape") {
      $.post('http://inventory/Close');
      $(".invRight").html('');
      $('.invLeft').html('');
    }
  };

  // Event listeners para os botões do topo
  $(".topButton[data-action='skins']").on('click', function () {
    $.post('http://inventory/OpenSkins', JSON.stringify({}));
    $.post('http://inventory/Close');
    $(".inventory").css('display', "none");
    $(".ui-tooltip").hide();
  });

  $(".topButton[data-action='collections']").on('click', function () {
    $.post('http://inventory/OpenCollections', JSON.stringify({}));
    $.post('http://inventory/Close');
    $(".inventory").css('display', "none");
    $(".ui-tooltip").hide();
  });

  $(".topButton[data-action='donations']").on('click', function () {
    $.post('http://inventory/OpenDonations', JSON.stringify({}));
    $.post('http://inventory/Close');
    $(".inventory").css('display', "none");
    $(".ui-tooltip").hide();
  });

  $(".topButton[data-action='leaderboard']").on('click', function () {
    $.post('http://inventory/OpenLeaderboard', JSON.stringify({}));
    $.post('http://inventory/Close');
    $(".inventory").css('display', "none");
    $(".ui-tooltip").hide();
  });
});

const updateDrag = () => {
  $(".populated").draggable({
    helper: "clone",
    'revert': false,
    'revertDuration': 0,
    'appendTo': '.inventory',
    'zIndex': 9999,
    'scroll': false,

    drag: function (event, ui) {
      var zoom = parseFloat($('.inventory').css('zoom')) || 1;

      var finalX = (event.pageX / zoom) - 56;
      var finalY = (event.pageY / zoom) - 56;

      ui.position.left = finalX;
      ui.position.top = finalY;

      ui.offset.left = finalX;
      ui.offset.top = finalY;
    }
  });
  $(".empty").droppable({
    'hoverClass': 'hoverControl',
    'drop': function (_0x34dd4f, _0x561564) {
      if (_0x561564.draggable.parent()[0x0] == undefined) {
        return;
      }
      const _0x419ed1 = _0x34dd4f.shiftKey;
      const _0x177f10 = _0x561564.draggable.parent()[0x0].className;
      if (_0x177f10 === undefined) {
        return;
      }
      const _0x27fdb2 = $(this).parent()[0x0].className;
      if (_0x177f10 === 'invRight' && _0x27fdb2 === "invRight") {
        return;
      }
      const _0x1002ef = {
        'key': _0x561564.draggable.data("item-key"),
        'slot': _0x561564.draggable.data("slot")
      };
      const _0x245f98 = $(this).data("slot");
      if (_0x1002ef.key === undefined || _0x245f98 === undefined) {
        return;
      }
      let _0x25d835 = 0x0;
      let _0x12a960 = parseInt(_0x561564.draggable.data('amount'));
      if (_0x419ed1) {
        _0x25d835 = _0x12a960;
      } else {
        if ($(".amount").val() == '' | parseInt($(".amount").val()) <= 0x0) {
          _0x25d835 = 0x1;
        } else {
          _0x25d835 = parseInt($(".amount").val());
        }
      }
      if (_0x25d835 > _0x12a960) {
        _0x25d835 = _0x12a960;
      }
      $(".populated, .empty, .use, .send, .trash").off("draggable droppable");
      let _0x505a6f = _0x561564.draggable.clone();
      let _0x1282fc = $(this).data("slot");
      if (_0x25d835 == _0x12a960) {
        let _0x43b373 = $(this).clone();
        let _0x328775 = _0x561564.draggable.data("slot");
        $(this).replaceWith(_0x505a6f);
        _0x561564.draggable.replaceWith(_0x43b373);
        $(_0x505a6f).data("slot", _0x1282fc);
        $(_0x43b373).data('slot', _0x328775);
      } else {
        let _0x336fe3 = _0x12a960 - _0x25d835;
        let _0xb9390e = parseFloat(_0x561564.draggable.data("peso"));
        let _0x247a0e = (_0x25d835 * _0xb9390e).toFixed(0x2);
        let _0x59caa1 = (_0x336fe3 * _0xb9390e).toFixed(0x2);
        _0x561564.draggable.data("amount", _0x336fe3);
        _0x505a6f.data("amount", _0x25d835);
        $(this).replaceWith(_0x505a6f);
        $(_0x505a6f).data("slot", _0x1282fc);
        _0x561564.draggable.children(".top").children('.itemAmount').html(ParseFormat(_0x561564.draggable.data("amount")) + 'x');
        _0x561564.draggable.children('.top').children(".itemWeight").html(_0x59caa1);
        $(_0x505a6f).children(".top").children(".itemAmount").html(ParseFormat(_0x505a6f.data('amount')) + 'x');
        $(_0x505a6f).children(".top").children(".itemWeight").html(_0x247a0e);
      }
      if (_0x177f10 === "invLeft" && _0x27fdb2 === 'invLeft') {
        $.post('http://inventory/Update', JSON.stringify({
          'item': _0x1002ef.key,
          'slot': _0x1002ef.slot,
          'target': _0x245f98,
          'amount': parseInt(_0x25d835)
        }));
      } else {
        if (_0x177f10 === "invRight" && _0x27fdb2 === "invLeft") {
          $.post("http://inventory/Pickup", JSON.stringify({
            'id': _0x561564.draggable.data('id').toString(),
            'target': _0x245f98.toString(),
            'route': _0x561564.draggable.data('route'),
            'amount': parseInt(_0x25d835)
          }));
        } else if (_0x177f10 === "invLeft" && _0x27fdb2 === "invRight") {
          $.post("http://inventory/Drops", JSON.stringify({
            'item': _0x1002ef.key,
            'slot': _0x1002ef.slot.toString(),
            'amount': parseInt(_0x25d835)
          }));
        }
      }
      $(".amount").val('');
      updateDrag();
    }
  });
  $(".populated").droppable({
    'hoverClass': "hoverControl",
    'drop': function (_0x453425, _0x58f864) {
      if (_0x58f864.draggable.parent()[0x0] == undefined) {
        return;
      }
      const _0x5121e1 = _0x453425.shiftKey;
      const _0x24cc57 = _0x58f864.draggable.parent()[0x0].className;
      if (_0x24cc57 === undefined) {
        return;
      }
      const _0x44622a = $(this).parent()[0x0].className;
      if (_0x24cc57 === 'invRight' && _0x44622a === "invRight") {
        return;
      }
      const _0x422bb9 = {
        'key': _0x58f864.draggable.data('item-key'),
        'slot': _0x58f864.draggable.data("slot")
      };
      const _0x4c2b0e = $(this).data("slot");
      if (_0x422bb9.key === undefined || _0x4c2b0e === undefined) {
        return;
      }
      let _0x391e5d = 0x0;
      let _0x1b5526 = parseInt(_0x58f864.draggable.data("amount"));
      if (_0x5121e1) {
        _0x391e5d = _0x1b5526;
      } else {
        if ($(".amount").val() == '' | parseInt($(".amount").val()) <= 0x0) {
          _0x391e5d = 0x1;
        } else {
          _0x391e5d = parseInt($(".amount").val());
        }
      }
      if (_0x391e5d > _0x1b5526) {
        _0x391e5d = _0x1b5526;
      }
      $(".populated, .empty, .use, .send, .trash").off("draggable droppable");
      if (_0x58f864.draggable.data("item-key") == $(this).data("item-key")) {
        let _0xf2041c = _0x391e5d + parseInt($(this).data('amount'));
        let _0x20b518 = _0x58f864.draggable.data('peso') * _0xf2041c;
        $(this).data("amount", _0xf2041c);
        $(this).children('.top').children(".itemAmount").html(ParseFormat(_0xf2041c) + 'x');
        $(this).children(".top").children(".itemWeight").html(_0x20b518.toFixed(0x2));
        if (_0x391e5d == _0x1b5526) {
          _0x58f864.draggable.replaceWith("<div class=\"item empty\" data-slot=\"" + _0x58f864.draggable.data("slot") + "\"></div>");
        } else {
          let _0x1f0c9a = _0x1b5526 - _0x391e5d;
          let _0x444e00 = parseFloat(_0x58f864.draggable.data('peso')) * _0x1f0c9a;
          _0x58f864.draggable.data("amount", _0x1f0c9a);
          _0x58f864.draggable.children('.top').children(".itemAmount").html(ParseFormat(_0x1f0c9a) + 'x');
          _0x58f864.draggable.children(".top").children(".itemWeight").html(_0x444e00.toFixed(0x2));
        }
      } else {
        if (_0x24cc57 === 'invRight' && _0x44622a === "invLeft") {
          return;
        }
        let _0x54a45a = _0x58f864.draggable.clone();
        let _0x10d7b3 = $(this).clone();
        let _0x1426f8 = _0x58f864.draggable.data("slot");
        let _0x1cac83 = $(this).data('slot');
        _0x58f864.draggable.replaceWith(_0x10d7b3);
        $(this).replaceWith(_0x54a45a);
        $(_0x54a45a).data('slot', _0x1cac83);
        $(_0x10d7b3).data("slot", _0x1426f8);
      }
      if (_0x24cc57 === 'invLeft' && _0x44622a === 'invLeft') {
        $.post("http://inventory/Update", JSON.stringify({
          'item': _0x422bb9.key,
          'slot': _0x422bb9.slot,
          'target': _0x4c2b0e,
          'amount': parseInt(_0x391e5d)
        }));
      } else {
        if (_0x24cc57 === 'invRight' && _0x44622a === "invLeft") {
          $.post("http://inventory/Pickup", JSON.stringify({
            'id': _0x58f864.draggable.data('id').toString(),
            'target': _0x4c2b0e.toString(),
            'route': _0x58f864.draggable.data("route"),
            'amount': parseInt(_0x391e5d)
          }));
        } else if (_0x24cc57 === 'invLeft' && _0x44622a === 'invRight') {
          $.post("http://inventory/Drops", JSON.stringify({
            'item': _0x422bb9.key,
            'slot': _0x422bb9.slot.toString(),
            'amount': parseInt(_0x391e5d)
          }));
        }
      }
      $(".amount").val('');
      updateDrag();
    }
  });
  $(".trash").droppable({
    'hoverClass': "hoverControl",
    'drop': function (_0x3923d9, _0x5bf337) {
      if (_0x5bf337.draggable.parent()[0x0] == undefined) {
        return;
      }
      const _0x456ea8 = _0x3923d9.shiftKey;
      const _0x8ef3e1 = _0x5bf337.draggable.parent()[0x0].className;
      if (_0x8ef3e1 === undefined || _0x8ef3e1 === "invRight") {
        return;
      }
      itemData = {
        'key': _0x5bf337.draggable.data("item-key"),
        'slot': _0x5bf337.draggable.data("slot")
      };
      if (itemData.key === undefined) {
        return;
      }
      let _0x26010e = $(".amount").val();
      if (_0x456ea8) {
        _0x26010e = _0x5bf337.draggable.data('amount');
      }
      $.post("http://inventory/Trash", JSON.stringify({
        'slot': itemData.slot,
        'amount': parseInt(_0x26010e)
      }));
      $(".amount").val('');
    }
  });
  $(".use").droppable({
    'hoverClass': "hoverControl",
    'drop': function (_0xf1a72, _0x174b3) {
      if (_0x174b3.draggable.parent()[0x0] == undefined) {
        return;
      }
      const _0x289ad3 = _0xf1a72.shiftKey;
      const _0xc54266 = _0x174b3.draggable.parent()[0x0].className;
      if (_0xc54266 === undefined || _0xc54266 === 'invRight') {
        return;
      }
      itemData = {
        'key': _0x174b3.draggable.data("item-key"),
        'slot': _0x174b3.draggable.data("slot")
      };
      if (itemData.key === undefined) {
        return;
      }
      let _0x268b7f = $(".amount").val();
      if (_0x289ad3) {
        _0x268b7f = _0x174b3.draggable.data("amount");
      }
      $.post('http://inventory/Use', JSON.stringify({
        'slot': itemData.slot,
        'amount': parseInt(_0x268b7f)
      }));
      $(".amount").val('');
    }
  });
  $(".send").droppable({
    'hoverClass': "hoverControl",
    'drop': function (_0x4ff5b5, _0x497052) {
      if (_0x497052.draggable.parent()[0x0] == undefined) {
        return;
      }
      const _0x45b8f1 = _0x4ff5b5.shiftKey;
      const _0x1f5735 = _0x497052.draggable.parent()[0x0].className;
      if (_0x1f5735 === undefined || _0x1f5735 === 'invRight') {
        return;
      }
      const _0x55848b = {
        'key': _0x497052.draggable.data('item-key'),
        'slot': _0x497052.draggable.data('slot')
      };
      if (_0x55848b.key === undefined) {
        return;
      }
      let _0x19777f = $(".amount").val();
      if (_0x45b8f1) {
        _0x19777f = _0x497052.draggable.data("amount");
      }
      $.post("http://inventory/Send", JSON.stringify({
        'slot': _0x55848b.slot,
        'amount': parseInt(_0x19777f)
      }));
      $(".amount").val('');
    }
  });
  $('.populated').on("auxclick", _0x22a991 => {
    if (_0x22a991.which === 0x3) {
      const _0x571806 = _0x22a991.target;
      const _0x31c42e = event.shiftKey;
      const _0x1de589 = $(_0x571806).parent()[0x0].className;
      if (_0x1de589 === undefined || _0x1de589 === 'invRight') {
        return;
      }
      itemData = {
        'key': $(_0x571806).data("item-key"),
        'slot': $(_0x571806).data("slot")
      };
      if (itemData.key === undefined) {
        return;
      }
      let _0x3a0079 = $('.amount').val();
      if (_0x31c42e) {
        _0x3a0079 = $(_0x571806).data('amount');
      }
      $.post("http://inventory/Use", JSON.stringify({
        'slot': itemData.slot,
        'amount': parseInt(_0x3a0079)
      }));
    }
  });
  $(".populated").tooltip({
    'create': function (_0x3153e7, _0x14500c) {
      $(this).tooltip({
        'content': $(this).attr('data-description'),
        'position': {
          'my': "center top + 10",
          'at': "center bottom",
          'collision': "flipfit"
        },
        'show': {
          'duration': 0xa
        },
        'hide': {
          'duration': 0xa
        }
      });
    }
  });
};

const colorPicker = _0x563264 => {
  var _0x212110 = "#2e6e4c";

  if (_0x563264 >= 100) {
    _0x212110 = "#2e6e4c";
  } else if (_0x563264 >= 0x33 && _0x563264 <= 0x4b) {
    _0x212110 = "#fcc458";
  } else if (_0x563264 >= 0x1a && _0x563264 <= 0x32) {
    _0x212110 = "#fc8a58";
  } else if (_0x563264 < 0x1a) {
    _0x212110 = "#fc5858";
  }

  return _0x212110;
};

const Backpack = () => {
  $.post("http://inventory/Inventory", JSON.stringify({}), _0x426f87 => {
    $("#weightTextLeft").html(Number(_0x426f87.Weight).toFixed(0x2) + "\xA0\xA0\xA0/\xA0\xA0\xA0" + Number(_0x426f87.MaxWeight).toFixed(0x2));
    $("#weightBarLeft").html("<div id=\"weightContent\" style=\"width: " + _0x426f87.Weight / _0x426f87.MaxWeight * 0x64 + "%\"></div>");
    $(".invLeft").html('');
    $(".invRight").html('');

    if (_0x426f87.MaxWeight > 0x64) {
      _0x426f87.MaxWeight = 0x64;
    }

    const hasDrops = _0x426f87.Drops && _0x426f87.Drops.length > 0;

    if (hasDrops) {
      $(".sections").removeClass("no-drops");
      $("#weight").removeClass("no-drops");
    } else {
      $(".sections").addClass("no-drops");
      $("#weight").addClass("no-drops");
    }

    const _0x2fd5ef = hasDrops ? _0x426f87.Drops.sort((_0x36c3e4, _0x6c5e3f) => _0x36c3e4.Name > _0x6c5e3f.Name ? 0x1 : -0x1) : [];

    for (let _0x18f99e = 0x1; _0x18f99e <= 50; _0x18f99e++) {
      const _0x44b12f = _0x18f99e.toString();

      if (_0x426f87.Inventory[_0x44b12f] !== undefined) {
        var _0x5554e3 = _0x426f87.Inventory[_0x44b12f];

        var hasDurability = false;
        var _0x3f847c = 0;

        if (_0x5554e3.durabilityPercent !== undefined && _0x5554e3.durabilityPercent !== null && _0x5554e3.durabilityPercent > 0) {
          hasDurability = true;
          _0x3f847c = parseFloat(_0x5554e3.durabilityPercent);
        } else if (_0x5554e3.charges !== undefined && _0x5554e3.charges !== null && _0x5554e3.charges > 0) {
          hasDurability = true;
          _0x3f847c = _0x5554e3.charges;
        } else if (_0x5554e3.durability !== undefined && _0x5554e3.durability !== null &&
          _0x5554e3.days !== undefined && _0x5554e3.days !== null && _0x5554e3.days > 0) {
          hasDurability = true;
          var _0x2deda8 = 0x15180 * _0x5554e3.days;
          var _0x4e0cbf = (_0x2deda8 - (_0x5554e3.durability || 0x0)) / _0x2deda8;
          _0x3f847c = _0x4e0cbf * 0x64;
        }

        if (hasDurability) {
          if (_0x3f847c < 1) _0x3f847c = 1;
          if (_0x3f847c > 100) _0x3f847c = 100;
        }

        var durabilityHTML = '';
        if (hasDurability) {
          durabilityHTML = '<div class="cDurability"><div class="durability" style="height: ' + _0x3f847c + '%; background: ' + colorPicker(_0x3f847c) + ';"></div></div>';
        }

        const _0x5177dd = '<div class="item populated" title="" ' +
          'style="' +
          'background-image: url(\'http://images.soulrpgg.com.br/soulimages/newImages/' + _0x5554e3.index + '.png\'); ' +
          'background-position: center !important; ' +
          'background-repeat: no-repeat !important; ' +
          'background-size: 65% !important; ' +
          'background-color: rgba(255, 255, 255, 0.05) !important; ' +
          'border: 1px solid rgba(255,255,255, 0.15) !important; ' +
          'transform: translateZ(0); ' +
          'will-change: border-color, box-shadow; ' +
          'backface-visibility: hidden; ' +
          'isolation: isolate;' +
          '" ' +
          'data-amount="' + _0x5554e3.amount + '" ' +
          'data-item-key="' + _0x5554e3.key + '" ' +
          'data-slot="' + _0x44b12f + '" ' +
          'data-peso="' + _0x5554e3.peso + '" ' +
          'data-description="' + _0x5554e3.desc + '">' +
          '<div class="top">' +
          '<div class="itemWeight">' + (_0x5554e3.peso * _0x5554e3.amount).toFixed(0x2) + '</div>' +
          '<div class="itemAmount">' + ParseFormat(_0x5554e3.amount) + 'x</div>' +
          '</div>' +
          durabilityHTML +
          '<div class="nameItem">' + _0x5554e3.name + '</div>' +
          '</div>';

        $(".invLeft").append(_0x5177dd);
      } else {
        const _0x3c95f1 = "<div class=\"item empty\" data-slot=\"" + _0x44b12f + "\" style=\"transform: translateZ(0); backface-visibility: hidden;\"></div>";
        $('.invLeft').append(_0x3c95f1);
      }
    }

    if (hasDrops) {
      for (let _0x3b5e9e = 0x1; _0x3b5e9e <= 0x14; _0x3b5e9e++) {
        const _0x36cf81 = _0x3b5e9e.toString();
        if (_0x2fd5ef[_0x3b5e9e - 0x1] !== undefined) {
          var _0x5554e3 = _0x2fd5ef[_0x3b5e9e - 0x1];
          const _0x30dc3e = "<div class=\"item populated\" " +
            "style=\"" +
            "background-image: url('http://images.soulrpgg.com.br/soulimages/newImages/" + _0x5554e3[0x5] + ".png'); " +
            "background-position: center !important; " +
            "background-repeat: no-repeat !important; " +
            "background-size: 65% !important; " +
            "background-color: rgba(255, 255, 255, 0.05) !important; " +
            "border: 1px solid rgba(255,255,255, 0.15) !important; " +
            "transform: translateZ(0); " +
            "backface-visibility: hidden; " +
            "isolation: isolate;" +
            "\" " +
            "data-item-key=\"" + _0x5554e3[0x0] + "\" " +
            "data-id=\"" + _0x5554e3[0x3] + "\" " +
            "data-amount=\"" + _0x5554e3[0x2] + "\" " +
            "data-route=\"" + _0x5554e3[0x1] + "\" " +
            "data-slot=\"" + _0x36cf81 + "\">" +
            "<div class=\"top\">" +
            "<div class=\"itemWeight\">" + (_0x5554e3[0x4] * _0x5554e3[0x2]).toFixed(0x2) + "</div>" +
            "<div class=\"itemAmount\">" + ParseFormat(_0x5554e3[0x2]) + "x</div>" +
            "</div>" +
            "<div class=\"nameItem\">" + _0x5554e3[0x6] + "</div>" +
            "</div>";
          $(".invRight").append(_0x30dc3e);
        } else {
          const _0xfb5e66 = "<div class=\"item empty\" data-slot=\"" + _0x36cf81 + "\" style=\"transform: translateZ(0); backface-visibility: hidden;\"></div>";
          $(".invRight").append(_0xfb5e66);
        }
      }
    }

    const invLeft = $(".invLeft")[0];
    if (invLeft) void invLeft.offsetHeight;
    if (hasDrops) {
      const invRight = $(".invRight")[0];
      if (invRight) void invRight.offsetHeight;
    }

    requestAnimationFrame(() => {
      updateDrag();
    });
  });
};

$(document).on('click', ".craft", function (_0x49ca27) {
  $.post('http://inventory/Craft');
});

const ParseFormat = _0xe8bef9 => {
  var _0xe8bef9 = _0xe8bef9.toString();
  var _0x184370 = '';
  var _0x3eb437 = 0x0;
  for (var _0xf0e8fe = _0xe8bef9.length; _0xf0e8fe > 0x0; _0xf0e8fe--) {
    _0x184370 += _0xe8bef9.substr(_0xf0e8fe - 0x1, 0x1) + (_0x3eb437 == 0x2 && _0xf0e8fe != 0x1 ? '.' : '');
    _0x3eb437 = _0x3eb437 == 0x2 ? 0x0 : _0x3eb437 + 0x1;
  }
  return _0x184370.split('').reverse().join('');
};